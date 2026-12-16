param([Parameter(Mandatory=$true)][string]$Db)
if($Db -notmatch '^VanDap_Fixture_BR_Ch4QA_[A-Za-z0-9]+Race$'){throw 'Name guard'}

sqlcmd -S . -E -C -b -I -W -s '|' -d $Db -Q "SET NOCOUNT ON; IF DB_NAME() <> '$Db' THROW 55990,'QA only',1; IF NOT EXISTS(SELECT 1 FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phuong_an=3 AND ket_qua_ap_dung='DA_AP_DUNG') THROW 55990,'Expected winning proposal',1; SELECT @@SPID AS retry_spid,SYSDATETIMEOFFSET() AS retry_at; BEGIN TRY EXEC dbo.usp_BR_ChuyenPhong 2,1; THROW 55999,'Retry unexpectedly succeeded',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55306 THROW; SELECT ERROR_NUMBER() AS expected_error; END CATCH; SELECT ma_don,ma_phong,ma_chang FROM dbo.v_TV2_PhongDangO WHERE ma_don IN (2,7);"
