-- TV5 · Sao lưu và phục hồi trên CSDL demo riêng (kế hoạch ngày 11–12, chương 7 báo cáo)
-- Chạy trong SSMS khi đang kết nối instance (cửa sổ ở database master là được).
-- Kịch bản minh họa: sao lưu → "lỡ tay" xóa dữ liệu → phục hồi ra một CSDL MỚI → so sánh.
--
-- Bản chất:
--   FULL backup chép toàn bộ trang dữ liệu + phần log cần thiết vào MỘT file .bak.
--   RESTORE dựng lại CSDL đúng như lúc backup. Phục hồi ra tên mới (WITH MOVE) để KHÔNG ghi đè
--   CSDL đang chạy — so sánh được dữ liệu cũ/mới và chép lại đúng phần bị mất.
--   WITH CHECKSUM: tính mã kiểm tra khi ghi; RESTORE VERIFYONLY đọc lại file xem có hỏng không.
--
-- SỬA 2 biến dưới đây cho máy của mình trước khi chạy:
--   @ThuMuc : thư mục SQL Server được phép ghi (Windows ví dụ C:\SQLBackup\ — phải tạo sẵn,
--             Linux/Docker ví dụ /var/opt/mssql/backup/).
--   @Nguon  : CSDL demo đã dựng theo database/README_tv5.md.
SET NOCOUNT ON;
DECLARE @ThuMuc nvarchar(260) = N'/var/opt/mssql/backup/';
DECLARE @Nguon  sysname       = N'HotelBooking_TV5_Demo';
DECLARE @Dich   sysname       = N'HotelBooking_TV5_PhucHoi';
DECLARE @File   nvarchar(400) = @ThuMuc + @Nguon + N'_full.bak';
DECLARE @Sql nvarchar(max);

IF DB_ID(@Nguon) IS NULL
    THROW 55950, N'Chưa có CSDL nguồn để sao lưu.', 1;

-- Bước 1. Sao lưu toàn bộ (COPY_ONLY: không làm lệch chuỗi backup chính thức nếu có).
SET @Sql = N'BACKUP DATABASE ' + QUOTENAME(@Nguon) + N' TO DISK = @f
             WITH COPY_ONLY, INIT, CHECKSUM, NAME = N''TV5 full demo'';';
EXEC sys.sp_executesql @Sql, N'@f nvarchar(400)', @f = @File;

-- Bước 2. Kiểm tra file sao lưu đọc được và không hỏng.
RESTORE VERIFYONLY FROM DISK = @File WITH CHECKSUM;

-- Bước 3. Ghi nhận số liệu trước sự cố.
SET @Sql = N'SELECT N''Trước sự cố'' AS thoi_diem, COUNT(*) AS so_dong_bang_gia FROM ' + QUOTENAME(@Nguon) + N'.dbo.BANG_GIA_PHONG;';
EXEC sys.sp_executesql @Sql;

-- Bước 4. Giả lập sự cố: xóa nhầm bảng giá hạng 2 (trigger audit vẫn ghi lại XOA_GIA — biết ai xóa).
SET @Sql = N'USE ' + QUOTENAME(@Nguon) + N';
             DELETE FROM dbo.BANG_GIA_PHONG WHERE ma_hang = 2;
             SELECT N''Sau khi xóa nhầm'' AS thoi_diem, COUNT(*) AS so_dong_bang_gia FROM dbo.BANG_GIA_PHONG;';
EXEC sys.sp_executesql @Sql;

-- Bước 5. Phục hồi ra CSDL MỚI. Phải đổi tên file vật lý (MOVE) vì file cũ vẫn đang được CSDL nguồn dùng.
--         Lấy tên logic của file dữ liệu/log từ chính file .bak bằng RESTORE FILELISTONLY.
DECLARE @Files TABLE (LogicalName nvarchar(128), PhysicalName nvarchar(260), [Type] char(1), FileGroupName nvarchar(128),
                      Size numeric(20,0), MaxSize numeric(20,0), FileId bigint, CreateLSN numeric(25,0), DropLSN numeric(25,0),
                      UniqueId uniqueidentifier, ReadOnlyLSN numeric(25,0), ReadWriteLSN numeric(25,0), BackupSizeInBytes bigint,
                      SourceBlockSize int, FileGroupId int, LogGroupGUID uniqueidentifier, DifferentialBaseLSN numeric(25,0),
                      DifferentialBaseGUID uniqueidentifier, IsReadOnly bit, IsPresent bit, TDEThumbprint varbinary(32),
                      SnapshotUrl nvarchar(360));
INSERT @Files EXEC (N'RESTORE FILELISTONLY FROM DISK = ''' + @File + N'''');

DECLARE @LogicData nvarchar(128) = (SELECT LogicalName FROM @Files WHERE [Type] = 'D');
DECLARE @LogicLog  nvarchar(128) = (SELECT LogicalName FROM @Files WHERE [Type] = 'L');
DECLARE @ThuMucData nvarchar(260) = CONVERT(nvarchar(260), SERVERPROPERTY('InstanceDefaultDataPath'));
DECLARE @ThuMucLog  nvarchar(260) = CONVERT(nvarchar(260), SERVERPROPERTY('InstanceDefaultLogPath'));

IF DB_ID(@Dich) IS NOT NULL
BEGIN
    SET @Sql = N'ALTER DATABASE ' + QUOTENAME(@Dich) + N' SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE ' + QUOTENAME(@Dich) + N';';
    EXEC sys.sp_executesql @Sql;
END;

SET @Sql = N'RESTORE DATABASE ' + QUOTENAME(@Dich) + N' FROM DISK = @f
             WITH MOVE @ld TO @pd, MOVE @ll TO @pl, CHECKSUM, RECOVERY;';
DECLARE @pd nvarchar(400) = @ThuMucData + @Dich + N'.mdf', @pl nvarchar(400) = @ThuMucLog + @Dich + N'_log.ldf';
EXEC sys.sp_executesql @Sql,
     N'@f nvarchar(400), @ld nvarchar(128), @pd nvarchar(400), @ll nvarchar(128), @pl nvarchar(400)',
     @f = @File, @ld = @LogicData, @pd = @pd, @ll = @LogicLog, @pl = @pl;

-- Bước 6. Đối chiếu: bản phục hồi còn đủ giá hạng 2, CSDL nguồn đang thiếu.
SET @Sql = N'SELECT N''Bản phục hồi'' AS csdl, COUNT(*) AS so_dong_bang_gia,
                    SUM(CASE WHEN ma_hang = 2 THEN 1 ELSE 0 END) AS gia_hang_2
             FROM ' + QUOTENAME(@Dich) + N'.dbo.BANG_GIA_PHONG
             UNION ALL
             SELECT N''CSDL đang chạy'', COUNT(*), SUM(CASE WHEN ma_hang = 2 THEN 1 ELSE 0 END)
             FROM ' + QUOTENAME(@Nguon) + N'.dbo.BANG_GIA_PHONG;';
EXEC sys.sp_executesql @Sql;

-- Bước 7. Chép lại đúng phần bị mất từ bản phục hồi về CSDL đang chạy (giữ nguyên mã cũ).
SET @Sql = N'USE ' + QUOTENAME(@Nguon) + N';
             SET IDENTITY_INSERT dbo.BANG_GIA_PHONG ON;
             INSERT dbo.BANG_GIA_PHONG (ma_gia, ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
             SELECT r.ma_gia, r.ma_hang, r.loai_dem, r.tu_ngay, r.den_ngay, r.don_gia, r.ma_nv_cap_nhat, r.luc_cap_nhat
             FROM ' + QUOTENAME(@Dich) + N'.dbo.BANG_GIA_PHONG AS r
             WHERE NOT EXISTS (SELECT 1 FROM dbo.BANG_GIA_PHONG AS g WHERE g.ma_gia = r.ma_gia);
             SET IDENTITY_INSERT dbo.BANG_GIA_PHONG OFF;
             SELECT N''Sau khi chép lại'' AS thoi_diem, COUNT(*) AS so_dong_bang_gia FROM dbo.BANG_GIA_PHONG;';
EXEC sys.sp_executesql @Sql;

-- Lịch sử backup/restore SQL Server tự ghi trong msdb: dùng làm minh chứng.
SELECT TOP (3) bs.database_name, bs.backup_start_date, bs.type AS loai, bmf.physical_device_name
FROM msdb.dbo.backupset AS bs
JOIN msdb.dbo.backupmediafamily AS bmf ON bmf.media_set_id = bs.media_set_id
WHERE bs.database_name = @Nguon
ORDER BY bs.backup_start_date DESC;

SELECT TOP (3) destination_database_name, restore_date, restore_type
FROM msdb.dbo.restorehistory
WHERE destination_database_name = @Dich
ORDER BY restore_date DESC;
