SET NOCOUNT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%'
   OR OBJECT_ID(N'dbo.usp_BR_DieuChinhHoaDon') IS NULL THROW 55990,'QA only',1;
DECLARE @hd int=(SELECT MIN(ma_hoa_don_phong) FROM dbo.HOA_DON_PHONG WHERE luc_chot IS NOT NULL);
IF @hd IS NULL THROW 55990,'Fixture needs a closed invoice',1;
CREATE USER qa_WorkManagerUnmapped WITHOUT LOGIN;
ALTER ROLE br_quan_ly ADD MEMBER qa_WorkManagerUnmapped;
CREATE USER qa_WorkReception WITHOUT LOGIN;
ALTER ROLE br_le_tan ADD MEMBER qa_WorkReception;
DECLARE @before int=(SELECT COUNT(*) FROM dbo.DIEU_CHINH_HOA_DON WHERE ma_hoa_don_phong=@hd);
BEGIN TRY
 EXECUTE AS USER='qa_WorkManagerUnmapped';
 SELECT @@SPID AS actor_spid, USER_NAME() AS actor;
 BEGIN TRY
  EXEC dbo.usp_BR_DieuChinhHoaDon @hd,-1,N'Work manager without mapping';
  THROW 55999,'Unmapped manager was accepted',1;
 END TRY BEGIN CATCH
  IF ERROR_NUMBER()<>55381 THROW;
  SELECT ERROR_NUMBER() AS expected_error;
 END CATCH;
 REVERT;
 EXECUTE AS USER='qa_WorkReception';
 SELECT @@SPID AS actor_spid, USER_NAME() AS actor;
 BEGIN TRY
  EXEC dbo.usp_BR_DieuChinhHoaDon @hd,-1,N'Work reception denied';
  THROW 55999,'Wrong role was accepted',1;
 END TRY BEGIN CATCH
  IF ERROR_NUMBER()<>229 THROW;
  SELECT ERROR_NUMBER() AS expected_error;
 END CATCH;
 REVERT;
END TRY BEGIN CATCH
 IF USER_NAME() IN ('qa_WorkManagerUnmapped','qa_WorkReception') REVERT;
 THROW;
END CATCH;
DECLARE @after int=(SELECT COUNT(*) FROM dbo.DIEU_CHINH_HOA_DON WHERE ma_hoa_don_phong=@hd);
SELECT @hd AS invoice_id,@before AS adjustment_rows_before,@after AS adjustment_rows_after;
IF @before<>@after THROW 55999,'Denied operation left a row',1;
PRINT 'PASS unmapped manager and wrong role denied, adjustment count unchanged';
