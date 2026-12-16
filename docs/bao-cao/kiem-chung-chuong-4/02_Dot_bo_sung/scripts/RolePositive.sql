
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' THROW 55990,'QA only',1;
SELECT @@SPID AS spid, DB_NAME() AS fixture;
DECLARE @actor int,@role sysname,@name sysname=N'qa_BR19_expected';
IF DB_NAME() LIKE '%Reception' SELECT @actor=1,@role='br_le_tan';
IF DB_NAME() LIKE '%Warehouse' SELECT @actor=2,@role='br_van_hanh';
IF DB_NAME() LIKE '%Cashier' SELECT @actor=3,@role='br_thu_ngan';
IF @actor IS NULL THROW 55990,'Unexpected case name',1;
CREATE USER qa_BR19_expected WITHOUT LOGIN;
DECLARE @roleSql nvarchar(300)=N'ALTER ROLE '+QUOTENAME(@role)+N' ADD MEMBER qa_BR19_expected';
EXEC sys.sp_executesql @roleSql;
UPDATE dbo.NHAN_VIEN SET sql_login=@name WHERE ma_nhan_vien=@actor;
DECLARE @hd int,@rc int;
BEGIN TRY
 EXECUTE AS USER='qa_BR19_expected';
 IF IS_ROLEMEMBER(@role)<>1 THROW 55999,'Incorrect fixture role',1;
 SELECT USER_NAME() AS principal,@role AS test_role,@actor AS matched_actor;
 IF @actor=1 EXEC dbo.usp_BR_GhiLienHeNhanPhong 2,@actor,'QA','KHONG_LIEN_LAC',NULL,N'Work BR19 mapped reception';
 IF @actor=2 EXEC dbo.usp_BR_NhapXuatKho 1,'NHAP',1,N'Work BR19 mapped warehouse',@actor;
 IF @actor=3 EXEC @rc=dbo.usp_TV4_ChotHoaDonPhong 3,@actor,0,@hd OUTPUT,0;
 REVERT;
END TRY BEGIN CATCH
 IF USER_NAME()='qa_BR19_expected' REVERT;
 THROW;
END CATCH;
IF @actor=1
BEGIN
 IF NOT EXISTS(SELECT 1 FROM dbo.LICH_SU_LIEN_HE WHERE ma_don=2 AND ma_le_tan=@actor AND ghi_chu=N'Work BR19 mapped reception')
  THROW 55999,'Missing committed contact',1;
 SELECT ma_lien_he,ma_don,ma_le_tan FROM dbo.LICH_SU_LIEN_HE WHERE ghi_chu=N'Work BR19 mapped reception';
END;
IF @actor=2
BEGIN
 IF NOT EXISTS(SELECT 1 FROM dbo.CHUNG_TU_KHO WHERE ma_nv_lap=@actor AND ly_do=N'Work BR19 mapped warehouse' AND trang_thai='DA_GHI_SO')
  THROW 55999,'Missing committed inventory document',1;
 SELECT ma_chung_tu,ma_nv_lap,trang_thai FROM dbo.CHUNG_TU_KHO WHERE ly_do=N'Work BR19 mapped warehouse';
END;
IF @actor=3
BEGIN
 IF @rc<>0 OR NOT EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_hoa_don_phong=@hd AND ma_chang=3 AND luc_chot IS NOT NULL)
  THROW 55999,'Invoice did not close',1;
 SELECT ma_hoa_don_phong,ma_chang,luc_chot FROM dbo.HOA_DON_PHONG WHERE ma_hoa_don_phong=@hd;
END;
PRINT 'PASS mapped principal normal workflow';
