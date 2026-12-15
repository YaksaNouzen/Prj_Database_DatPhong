-- Chỉ trên fixture chương 4 mới. Tạo và bỏ database user thử nghiệm, không tạo login.
SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET ARITHABORT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.v_BR_DonCuaKhach') IS NULL THROW 55990,'QA only',1;
CREATE USER qa_ch4_guest WITHOUT LOGIN; ALTER ROLE br_khach ADD MEMBER qa_ch4_guest;
DECLARE @orig sysname=(SELECT sql_login FROM dbo.KHACH_HANG WHERE ma_khach=1);
UPDATE dbo.KHACH_HANG SET sql_login='qa_ch4_guest' WHERE ma_khach=1;
BEGIN TRY
 EXECUTE AS USER='qa_ch4_guest';
 IF NOT EXISTS(SELECT 1 FROM dbo.v_BR_DonCuaKhach WHERE ma_don=1) OR EXISTS(SELECT 1 FROM dbo.v_BR_DonCuaKhach WHERE ma_don=2) THROW 55999,'customer visibility',1;
 BEGIN TRY EXEC dbo.usp_BR_YeuCauDoi 2,'DOI_NGAY',N'Thử sai khách'; THROW 55999,'cross-customer change',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55371 THROW; END CATCH;
 BEGIN TRY SELECT TOP(0) ma_don FROM dbo.DON_DAT_PHONG; THROW 55999,'base table readable',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>229 THROW; END CATCH;
 EXEC dbo.usp_BR_GuiPhanHoi N'QA đã trả',1;
 BEGIN TRY EXEC dbo.usp_BR_GuiPhanHoi N'QA sai khách',2; THROW 55999,'cross-customer feedback',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55374 THROW; END CATCH;
 REVERT;
END TRY BEGIN CATCH IF USER_NAME()='qa_ch4_guest' REVERT; UPDATE dbo.KHACH_HANG SET sql_login=@orig WHERE ma_khach=1; DROP USER qa_ch4_guest; THROW; END CATCH;
UPDATE dbo.KHACH_HANG SET sql_login=@orig WHERE ma_khach=1; DROP USER qa_ch4_guest;
PRINT 'PASS T1 customer cannot see or change another order, base read denied, own feedback accepted';
DECLARE @t datetime2(0)='20261201 14:00',@tu date='20300101',@den date='20300102';
BEGIN TRY INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(1,1,@tu,@tu); THROW 55999,'zero nights',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(2,'20261222','20261223',@t,NULL) WHERE ma_phong=3)
 OR EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(2,'20261221','20261222',@t,NULL) WHERE ma_phong=3) THROW 55999,'half-open dates',1;
PRINT 'PASS T2 zero nights rejected, departure date reusable';