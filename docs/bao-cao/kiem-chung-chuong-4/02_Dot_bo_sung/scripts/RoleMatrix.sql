SET NOCOUNT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%RoleMatrix' THROW 55990,'QA only',1;
CREATE USER qa_BR19_reception WITHOUT LOGIN;
CREATE USER qa_BR19_warehouse WITHOUT LOGIN;
CREATE USER qa_BR19_cashier WITHOUT LOGIN;
ALTER ROLE br_le_tan ADD MEMBER qa_BR19_reception;
ALTER ROLE br_van_hanh ADD MEMBER qa_BR19_warehouse;
ALTER ROLE br_thu_ngan ADD MEMBER qa_BR19_cashier;
DECLARE @beforeContact int=(SELECT COUNT(*) FROM dbo.LICH_SU_LIEN_HE),
        @beforeStock int=(SELECT COUNT(*) FROM dbo.CHUNG_TU_KHO),
        @beforeInvoice int=(SELECT COUNT(*) FROM dbo.HOA_DON_PHONG);
DECLARE @actual table(principal sysname, reception int, warehouse int, cashier int);
BEGIN TRY
 EXECUTE AS USER='qa_BR19_reception';
 INSERT @actual SELECT USER_NAME(),HAS_PERMS_BY_NAME('dbo.usp_BR_GhiLienHeNhanPhong','OBJECT','EXECUTE'),
 HAS_PERMS_BY_NAME('dbo.usp_BR_NhapXuatKho','OBJECT','EXECUTE'),HAS_PERMS_BY_NAME('dbo.usp_TV4_ChotHoaDonPhong','OBJECT','EXECUTE');
 REVERT;
 EXECUTE AS USER='qa_BR19_warehouse';
 INSERT @actual SELECT USER_NAME(),HAS_PERMS_BY_NAME('dbo.usp_BR_GhiLienHeNhanPhong','OBJECT','EXECUTE'),
 HAS_PERMS_BY_NAME('dbo.usp_BR_NhapXuatKho','OBJECT','EXECUTE'),HAS_PERMS_BY_NAME('dbo.usp_TV4_ChotHoaDonPhong','OBJECT','EXECUTE');
 REVERT;
 EXECUTE AS USER='qa_BR19_cashier';
 INSERT @actual SELECT USER_NAME(),HAS_PERMS_BY_NAME('dbo.usp_BR_GhiLienHeNhanPhong','OBJECT','EXECUTE'),
 HAS_PERMS_BY_NAME('dbo.usp_BR_NhapXuatKho','OBJECT','EXECUTE'),HAS_PERMS_BY_NAME('dbo.usp_TV4_ChotHoaDonPhong','OBJECT','EXECUTE');
 REVERT;
END TRY BEGIN CATCH
 IF USER_NAME() IN ('qa_BR19_reception','qa_BR19_warehouse','qa_BR19_cashier') REVERT;
 THROW;
END CATCH;
SELECT @@SPID AS spid,* FROM @actual;
SELECT @beforeContact AS contacts_before,(SELECT COUNT(*) FROM dbo.LICH_SU_LIEN_HE) AS contacts_after,
 @beforeStock AS stock_before,(SELECT COUNT(*) FROM dbo.CHUNG_TU_KHO) AS stock_after,
 @beforeInvoice AS invoices_before,(SELECT COUNT(*) FROM dbo.HOA_DON_PHONG) AS invoices_after;
IF EXISTS(SELECT principal,ISNULL(reception,0),ISNULL(warehouse,0),ISNULL(cashier,0) FROM @actual
 EXCEPT SELECT * FROM (VALUES('qa_BR19_reception',1,0,0),('qa_BR19_warehouse',0,1,0),('qa_BR19_cashier',0,0,1)) AS e(p,r,w,c))
 OR @beforeContact<>(SELECT COUNT(*) FROM dbo.LICH_SU_LIEN_HE)
 OR @beforeStock<>(SELECT COUNT(*) FROM dbo.CHUNG_TU_KHO)
 OR @beforeInvoice<>(SELECT COUNT(*) FROM dbo.HOA_DON_PHONG)
 THROW 55999,'Unexpected effective permissions or business data change',1;
PRINT 'PASS effective role matrix';
