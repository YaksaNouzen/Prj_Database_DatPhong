-- 006 | TV5. Dùng DB QA trống đã cài 001 và 003, có quyền BACKUP/RESTORE.
-- @Chay=1 tạo đúng một khách giả, COPY_ONLY, xóa dòng giả và phục hồi bản sao sang DB mới.
-- File backup và DB phục hồi được giữ để đối chiếu. Không chạy trên DB có dữ liệu.
DECLARE @Chay bit=0;
IF @Chay=0 BEGIN PRINT N'006: đặt @Chay=1 trên DB QA trống.'; RETURN; END;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 OR NOT EXISTS(
 SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.003' AND CONVERT(nvarchar(40),value)=N'25-v3')
 THROW 56100,N'Chọn DB QA riêng đã cài 001 và 003 bản 25.',1;

IF EXISTS(SELECT 1 FROM sys.dm_db_partition_stats s JOIN sys.tables t ON t.object_id=s.object_id WHERE s.index_id IN(0,1) AND s.row_count>0)
 THROW 56120,N'Nguồn demo sao lưu phải là DB QA chưa có dữ liệu.',1;

DECLARE @DbNguon sysname = DB_NAME();
DECLARE @Tek varchar(32) = REPLACE(CONVERT(varchar(36), NEWID()), '-', '');
DECLARE @DbPhucHoi sysname = CONCAT(N'HotelVD30_PhucHoi_', CONVERT(char(8), GETDATE(),112), N'_', LEFT(@Tek,8));
DECLARE @ThuMucBak nvarchar(4000) = CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultBackupPath'));
DECLARE @ThuMucData nvarchar(4000) = CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultDataPath'));
DECLARE @ThuMucLog nvarchar(4000) = CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultLogPath'));
DECLARE @DataLogical sysname, @LogLogical sysname, @Lenh nvarchar(max);

-- Bản vấn đáp có 1 file data và 1 file log. Từ chối nếu cấu trúc đã đổi.
IF (SELECT COUNT(*) FROM sys.database_files) <> 2
    THROW 53802, N'Script demo chỉ dùng cho database có một file data và một file log.', 1;
SELECT @DataLogical = name FROM sys.database_files WHERE type=0;
SELECT @LogLogical  = name FROM sys.database_files WHERE type=1;
IF @DataLogical IS NULL OR @LogLogical IS NULL OR @ThuMucBak IS NULL
   OR @ThuMucData IS NULL OR @ThuMucLog IS NULL OR DB_ID(@DbPhucHoi) IS NOT NULL
    THROW 53803, N'Không xác định được thư mục sao lưu/phục hồi hoặc DB đích đã tồn tại.', 1;

DECLARE @Bak nvarchar(4000) = CONCAT(@ThuMucBak,N'\',@DbPhucHoi,N'.bak');
DECLARE @Mdf nvarchar(4000) = CONCAT(@ThuMucData,N'\',@DbPhucHoi,N'.mdf');
DECLARE @Ldf nvarchar(4000) = CONCAT(@ThuMucLog,N'\',@DbPhucHoi,N'_log.ldf');
DECLARE @Email nvarchar(254) = CONCAT(N'backup-', @Tek, N'@example.invalid');
DECLARE @DienThoai varchar(20) = CONCAT('00', RIGHT(CONCAT('0000000000',
    CONVERT(varchar(11),CONVERT(bigint,CONVERT(varbinary(4),LEFT(@Tek,8),2)))),10));
DECLARE @MaKhach int, @Truoc int, @SauXoa int, @SauPhucHoi int;

-- [B1] Tạo một dòng minh họa trong bảng thật của bộ vấn đáp.
BEGIN TRY
INSERT dbo.KHACH_HANG(ho_ten,so_dien_thoai,email,trang_thai)
VALUES(N'Khách giả phục hồi',@DienThoai,@Email,'HOAT_DONG');
SET @MaKhach=CONVERT(int,SCOPE_IDENTITY());
SELECT @Truoc=COUNT(*) FROM dbo.KHACH_HANG WHERE ma_khach=@MaKhach AND email=@Email;
IF @Truoc<>1 THROW 53804,N'Không tạo được dòng khách giả.',1;
RAISERROR(N'B1: Đã tạo khách giả.',10,1) WITH NOWAIT;

-- [B2] Sao lưu đầy đủ dạng COPY_ONLY và kiểm tra file sao lưu.
BACKUP DATABASE @DbNguon TO DISK=@Bak WITH COPY_ONLY, CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@Bak WITH CHECKSUM;
RAISERROR(N'B2: BACKUP và VERIFYONLY xong.',10,1) WITH NOWAIT;

-- [B3] Mô phỏng xóa nhầm. Chỉ xóa đúng mã và email do lần chạy này tạo.
DELETE FROM dbo.KHACH_HANG WHERE ma_khach=@MaKhach AND email=@Email;
IF @@ROWCOUNT<>1 THROW 53805,N'Không xóa được đúng một dòng khách giả.',1;
SELECT @SauXoa=COUNT(*) FROM dbo.KHACH_HANG WHERE ma_khach=@MaKhach AND email=@Email;
IF @SauXoa<>0 THROW 53806,N'Dòng thử vẫn tồn tại ở nguồn.',1;
RAISERROR(N'B3: Khách giả đã mất ở DB nguồn.',10,1) WITH NOWAIT;

-- [B4] Phục hồi sang DB khác. MOVE đặt file data/log vào tên mới.
RESTORE DATABASE @DbPhucHoi FROM DISK=@Bak
WITH MOVE @DataLogical TO @Mdf, MOVE @LogLogical TO @Ldf, CHECKSUM, RECOVERY;

SET @Lenh=N'SELECT @So=COUNT(*) FROM '+QUOTENAME(@DbPhucHoi)
         +N'.dbo.KHACH_HANG WHERE ma_khach=@Ma AND email=@Thu;';
EXEC sys.sp_executesql @Lenh,N'@Ma int,@Thu nvarchar(254),@So int OUTPUT',
     @Ma=@MaKhach,@Thu=@Email,@So=@SauPhucHoi OUTPUT;
IF @SauPhucHoi<>1 THROW 53807,N'Không tìm thấy dòng khách giả trong DB phục hồi.',1;

-- [MINH-CHUNG] Chụp lưới này khi vấn đáp: 1 → 0 → 1.
SELECT @Truoc AS truoc_xoa, @SauXoa AS sau_xoa, @SauPhucHoi AS sau_phuc_hoi,
       @MaKhach AS ma_khach_minh_hoa, @DbNguon AS db_nguon, @DbPhucHoi AS db_phuc_hoi, @Bak AS file_backup;

END TRY BEGIN CATCH
 IF @MaKhach IS NOT NULL DELETE dbo.KHACH_HANG WHERE ma_khach=@MaKhach AND email=@Email;
 THROW;
END CATCH;