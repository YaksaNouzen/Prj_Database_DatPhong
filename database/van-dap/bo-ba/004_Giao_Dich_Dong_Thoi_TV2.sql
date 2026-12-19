-- 004 | TV2, BR03–04. Dùng một DB QA trống đã cài 001 và 003.
-- Chạy CHUAN_BI một lần. Mở hai tab, chọn A và B với cùng @GioChay (giờ SQL Server, sắp tới).
-- Sau đó chạy KIEM. Hai đơn cùng kỳ, hai phiên gọi đúng usp_TV2_GiuPhong.
-- Fixture được giữ trong QA để trình bày, dùng DB QA mới để lặp lại. Mặc định chỉ hiện hướng dẫn.
DECLARE @Pha varchar(12)='HUONG_DAN', @GioChay time(0)=NULL;
IF @Pha='HUONG_DAN'
BEGIN PRINT N'Chọn CHUAN_BI, A/B (cùng giờ), rồi KIEM trên DB QA riêng.'; RETURN; END;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 OR NOT EXISTS(
 SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.003' AND CONVERT(nvarchar(40),value)=N'25-v3')
 THROW 56100,N'Chọn DB QA riêng đã cài 001 và 003 bản 25.',1;

DECLARE @Phong int=(SELECT ma_phong FROM dbo.PHONG WHERE so_phong=N'QA30-RACE'),@Don int,@Nguoi int;
IF @Pha='CHUAN_BI'
BEGIN
 IF EXISTS(SELECT 1 FROM sys.dm_db_partition_stats s JOIN sys.tables t ON t.object_id=s.object_id WHERE s.index_id IN(0,1) AND s.row_count>0)
 THROW 56101,N'Chuẩn bị trên DB QA mới, chưa có dữ liệu.',1;
 DECLARE @Vai int,@Hang int,@Khach int,@Luot int,@HomNay date=CONVERT(date,SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
 BEGIN TRY BEGIN TRAN;

 INSERT dbo.NHAN_VIEN(ho_ten,trang_thai,ma_vai_tro,sql_login) VALUES(N'QA lễ tân','HOAT_DONG','LE_TAN',N'QA30RACE'); SET @Nguoi=SCOPE_IDENTITY();
 INSERT dbo.KHACH_HANG(ho_ten,so_dien_thoai,trang_thai) VALUES(N'QA khách','0000000304','HOAT_DONG'); SET @Khach=SCOPE_IDENTITY();
 INSERT dbo.LUOT_LUU_TRU(ma_khach) VALUES(@Khach); SET @Luot=SCOPE_IDENTITY();
 INSERT dbo.HANG_PHONG(ten_hang,trang_thai,gia_co_so_dem) VALUES(N'QA Standard','MO_BAN',1350000); SET @Hang=SCOPE_IDENTITY();
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA30-RACE',@Hang,'DANG_KINH_DOANH');
 INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di)
 VALUES(@Luot,@Hang,DATEADD(day,1,@HomNay),DATEADD(day,3,@HomNay)),(@Luot,@Hang,DATEADD(day,1,@HomNay),DATEADD(day,3,@HomNay));
 COMMIT; PRINT N'004: Đã chuẩn bị một phòng, hai đơn cùng kỳ.';
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
 RETURN;
END;
IF @Phong IS NULL THROW 56102,N'Chưa chạy CHUAN_BI.',1;
IF @Pha IN('A','B')
BEGIN
 IF @GioChay IS NULL OR @GioChay<=CONVERT(time(0),GETDATE()) OR DATEDIFF(second,CONVERT(time(0),GETDATE()),@GioChay)>120
 THROW 56103,N'Chọn giờ SQL Server trong 120 giây tới, giống nhau ở hai tab.',1;
 SELECT @Don=CASE WHEN @Pha='A' THEN MIN(ma_don) ELSE MAX(ma_don) END FROM dbo.DON_DAT_PHONG WHERE ma_hang=(SELECT ma_hang FROM dbo.PHONG WHERE ma_phong=@Phong);
 SELECT @Nguoi=ma_nhan_vien FROM dbo.NHAN_VIEN WHERE sql_login=N'QA30RACE';
 SELECT @@SPID AS phien,@Pha AS tab,@Don AS ma_don,@GioChay AS moc_chung;
 DECLARE @LucBatDau char(8)=CONVERT(char(8),@GioChay,108);
 WAITFOR TIME @LucBatDau;
 BEGIN TRY
  EXEC dbo.usp_TV2_GiuPhong @Don,@Phong,@Nguoi;
  SELECT @@SPID AS phien,N'GIỮ THÀNH CÔNG' AS ket_qua;
 END TRY BEGIN CATCH
  IF ERROR_NUMBER()<>53006 THROW;
  SELECT @@SPID AS phien,ERROR_NUMBER() AS ma_loi,N'PHÒNG ĐÃ BỊ GIỮ' AS ket_qua;
 END CATCH;
 RETURN;
END;
IF @Pha<>'KIEM' THROW 56104,N'Pha không hợp lệ.',1;
IF (SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG WHERE ma_phong=@Phong)<>1
 THROW 56105,N'Không có đúng một lượt giữ từ hai phiên.',1;
SELECT N'PASS: một lượt giữ' AS ket_qua,ma_giu,ma_don,ma_phong FROM dbo.LUOT_GIU_PHONG WHERE ma_phong=@Phong;
