-- 005 | TV2, BR19/35. Chỉ chạy trên DB QA riêng. Đặt @Chay=1 để demo.
-- User WITHOUT LOGIN và role riêng nằm trong giao dịch rollback. Không tạo login hoặc đổi quyền user thật.
DECLARE @Chay bit=0;
IF @Chay=0 BEGIN PRINT N'005: đặt @Chay=1 trên DB QA để kiểm quyền đọc.'; RETURN; END;
SET NOCOUNT ON;
-- Lỗi 229 là kỳ vọng trong ca âm; giao dịch vẫn cần REVERT rồi ROLLBACK.
SET XACT_ABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 OR NOT EXISTS(
 SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.003' AND CONVERT(nvarchar(40),value)=N'25-v3')
 THROW 56100,N'Chọn DB QA riêng đã cài 001 và 003 bản 25.',1;

IF DATABASE_PRINCIPAL_ID(N'qa_vd30_buong_phong') IS NOT NULL OR DATABASE_PRINCIPAL_ID(N'qa_vd30_nguoi_doc') IS NOT NULL
 THROW 56110,N'Tên role/user thử đã tồn tại. Chọn DB QA khác.',1;
BEGIN TRY
 BEGIN TRAN;
 CREATE ROLE qa_vd30_buong_phong AUTHORIZATION dbo;
 CREATE USER qa_vd30_nguoi_doc WITHOUT LOGIN;
 ALTER ROLE qa_vd30_buong_phong ADD MEMBER qa_vd30_nguoi_doc;
 GRANT SELECT ON dbo.v_TV2_BuongPhong_PhongDangO TO qa_vd30_buong_phong;
 DENY SELECT ON dbo.KHACH_HANG TO qa_vd30_buong_phong;
 EXECUTE AS USER='qa_vd30_nguoi_doc';
 BEGIN TRY
  EXEC(N'SELECT TOP(5) * FROM dbo.v_TV2_BuongPhong_PhongDangO;');
  BEGIN TRY
   EXEC(N'SELECT TOP(0) * FROM dbo.KHACH_HANG;');
   THROW 56111,N'Sai: đọc được bảng khách hàng.',1;
  END TRY BEGIN CATCH IF ERROR_NUMBER()<>229 THROW; END CATCH;
  REVERT;
 END TRY BEGIN CATCH REVERT; THROW; END CATCH;
 ROLLBACK;
 IF DATABASE_PRINCIPAL_ID(N'qa_vd30_buong_phong') IS NOT NULL OR DATABASE_PRINCIPAL_ID(N'qa_vd30_nguoi_doc') IS NOT NULL
 THROW 56112,N'Chưa dọn đầy đủ quyền thử.',1;
 SELECT N'PASS: đọc view, từ chối bảng gốc (229), đã rollback role và user' AS ket_qua;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
