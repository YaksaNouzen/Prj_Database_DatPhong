
param([Parameter(Mandatory=$true)][string]$Db)
$ErrorActionPreference='Stop'
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
if($Db -notmatch '^VanDap_Fixture_BR_Ch4QA_[A-Za-z0-9]+Race$'){throw 'Name guard'}
$flags=@('-S','.','-E','-C','-b','-l','5','-I','-W','-s','|')
function Show-HotelState {
 & sqlcmd @flags -d $Db -Q "SET NOCOUNT ON; SELECT DB_NAME() AS db,@@SPID AS observer_spid; SELECT ma_don,ma_phong,ma_chang FROM dbo.v_TV2_PhongDangO WHERE ma_don IN(2,7); SELECT c.ma_don,c.ma_chang,c.ma_phong,c.tu_dem,c.den_dem,c.gio_ra_thuc_te,h.ma_hoa_don_phong FROM dbo.CHANG_LUU_TRU c LEFT JOIN dbo.HOA_DON_PHONG h ON h.ma_chang=c.ma_chang WHERE c.ma_don IN(2,7); SELECT v.ma_phieu_vh,v.ma_chang,v.ma_chang_dich,v.ma_phong_dich,d.ma_phieu_vh AS cleaning_id FROM dbo.VAN_HANH_PHONG v JOIN dbo.PHONG p ON p.ma_phong=v.ma_phong_dich AND p.so_phong='QA-RACE-D' LEFT JOIN dbo.VAN_HANH_PHONG d ON d.ma_phieu_ban_giao=v.ma_phieu_vh; SELECT a.ma_phuong_an,a.ma_don_truc_tiep,a.ket_qua_ap_dung FROM dbo.PHUONG_AN_DOI_PHONG a JOIN dbo.PHONG p ON p.ma_phong=a.ma_phong_de_xuat AND p.so_phong='QA-RACE-D';"
 if($LASTEXITCODE -ne 0){throw 'Observation failed'}
}
Show-HotelState
$barrier = (& sqlcmd @flags -h -1 -d $Db -Q "SET NOCOUNT ON; IF dbo.ufn_BR_GioChuyenPhong(CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'))=0 THROW 55990,'Outside business window',1; IF (SELECT COUNT(*) FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phuong_an IN(2,3) AND ket_qua_phan_hoi='DONG_Y' AND ket_qua_ap_dung IS NULL)<>2 THROW 55990,'Unexpected proposals',1; SELECT CONVERT(char(8),DATEADD(second,12,SYSDATETIME()),108);").Trim()
if($LASTEXITCODE -ne 0 -or $barrier -notmatch '^\d\d:\d\d:\d\d$'){throw 'Barrier setup failed'}
$jobs = foreach($pa in 2,3){
 Start-Job -ArgumentList $Db,$pa,$barrier -ScriptBlock {
  param($Db,$pa,$barrier)
  $q="SET NOCOUNT ON; SET IMPLICIT_TRANSACTIONS OFF; SELECT @@SPID AS spid,$pa AS proposal,'$barrier' AS barrier,SYSDATETIME() AS ready; WAITFOR TIME '$barrier'; SELECT SYSDATETIME() AS started; BEGIN TRY EXEC dbo.usp_BR_ChuyenPhong $pa,1; SELECT @@SPID AS spid,$pa AS proposal,0 AS error_number,SYSDATETIME() AS finished; END TRY BEGIN CATCH SELECT @@SPID AS spid,$pa AS proposal,ERROR_NUMBER() AS error_number,SYSDATETIME() AS finished; END CATCH;"
  & sqlcmd -S . -E -C -b -I -W -s '|' -d $Db -Q $q
 }
}
foreach($job in $jobs){Receive-Job $job -Wait}
Show-HotelState
