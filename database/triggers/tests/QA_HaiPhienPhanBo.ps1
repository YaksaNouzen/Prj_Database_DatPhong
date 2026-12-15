param([Parameter(Mandatory)][string]$Database,[string]$Instance='.\MSSQLSERVER01')
$ErrorActionPreference='Stop'
if ($Database -notmatch '^VanDap_Fixture_BR_Ch4QA_[a-zA-Z0-9]+$'){throw 'Chỉ chạy trên DB QA chương 4.'}
function Sql([string]$Query) {
 $lines=& sqlcmd -S $Instance -E -C -b -d $Database -h -1 -W -Q ("SET NOCOUNT ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON; "+$Query)
 if($LASTEXITCODE){throw ($lines -join [Environment]::NewLine)}
 $lines
}
# Dựng QA_ChotPhi.sql trước. Chọn hóa đơn chưa đưa vào bất kỳ hóa đơn tổng nào.
$bill=[int]((Sql "SELECT h.ma_hoa_don_phong FROM dbo.HOA_DON_PHONG h WHERE h.ma_chang=3 AND h.luc_chot IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_TONG t WHERE t.ma_hoa_don_phong=h.ma_hoa_don_phong)") -join '').Trim()
if(!$bill){throw 'Cần DB mới đã chạy QA_ChotPhi.'}
$sum=[long]((Sql "SELECT con_phai_thu FROM dbo.ufn_TV4_TongHopHoaDon($bill)") -join '').Trim()
$visit=[int]((Sql "SELECT d.ma_luot FROM dbo.HOA_DON_PHONG h JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=h.ma_chang JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don WHERE h.ma_hoa_don_phong=$bill") -join '').Trim()
$tag='QA-RACE-'+[guid]::NewGuid().ToString('N')
$receipt=Sql "BEGIN TRAN; DECLARE @m datetime2(0)=SYSDATETIME(); INSERT dbo.HOA_DON_TONG(ma_luot,ma_giao_dich_thanh_toan,luc_thanh_toan,ma_nv_lap) VALUES($visit,'$tag',@m,3); INSERT dbo.CHI_TIET_HOA_DON_TONG VALUES(SCOPE_IDENTITY(),$bill); INSERT dbo.KHOAN_THU(ma_luot,ma_giao_dich_thu,loai_thu,so_tien_thu,phuong_thuc,luc_thu,ma_nv_thu) OUTPUT inserted.ma_khoan_thu VALUES($visit,'$tag-A','TRA_TRUOC',$sum,'THE',@m,3),($visit,'$tag-B','TRA_TRUOC',$sum,'THE',@m,3); COMMIT;"
if($receipt.Count -ne 2){throw 'Cần đúng hai khoản thu.'}
$at=(Get-Date).AddSeconds(8).ToString('HH:mm:ss')
$jobs=foreach($line in $receipt){$id=[int]$line;Start-Job -ArgumentList $Instance,$Database,$id,$bill,$sum,$at -ScriptBlock {
 param($Instance,$Database,$id,$bill,$sum,$at)
 $q="SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON; SET NOCOUNT ON; SELECT @@SPID AS session_id; WAITFOR TIME '$at'; BEGIN TRY INSERT dbo.PHAN_BO_THU VALUES($id,$bill,$sum); PRINT 'COMMITTED'; END TRY BEGIN CATCH IF ERROR_NUMBER() NOT IN(54114,1205) THROW; SELECT ERROR_NUMBER() AS refused; END CATCH;"
 & sqlcmd -S $Instance -E -C -b -d $Database -Q $q
 if($LASTEXITCODE){throw 'Lỗi ngoài dự kiến khi phân bổ.'}
}}
try {$jobs | Wait-Job | Receive-Job -ErrorAction Stop} finally {$jobs | Remove-Job -Force}
Sql "IF (SELECT COUNT(*) FROM dbo.PHAN_BO_THU WHERE ma_hoa_don_phong=$bill)<>1 OR (SELECT con_phai_thu FROM dbo.ufn_TV4_TongHopHoaDon($bill))<>0 THROW 55999,'allocation mismatch',1; PRINT 'PASS exactly one allocation and balance zero';"
