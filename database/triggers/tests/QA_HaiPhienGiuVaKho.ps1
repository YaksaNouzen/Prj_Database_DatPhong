param([Parameter(Mandatory)][string]$Database,[string]$Instance='.\MSSQLSERVER01')
$ErrorActionPreference='Stop'
if ($Database -notmatch '^VanDap_Fixture_BR_Ch4QA_[A-Za-z0-9]+$'){throw 'Chỉ dùng fixture chương 4.'}
function Sql($q){$out=& sqlcmd -S $Instance -C -E -b -W -h -1 -d $Database -Q ("SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET ARITHABORT ON; "+$q); if($LASTEXITCODE){throw ($out -join ' ')};$out}
function Race($first,$second){
 $at=(Get-Date).AddSeconds(5).ToString('HH:mm:ss')
 $jobs=foreach($cmd in $first,$second){Start-Job -ArgumentList $Instance,$Database,$at,$cmd -ScriptBlock {
 param($inst,$db,$at,$cmd)
 $out=& sqlcmd -S $inst -C -E -b -d $db -Q ("SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET ARITHABORT ON; SELECT @@SPID AS session_id; WAITFOR TIME '$at'; BEGIN TRY "+$cmd+"; PRINT 'COMMIT'; END TRY BEGIN CATCH SELECT ERROR_NUMBER() AS refused; END CATCH;"); if($LASTEXITCODE){throw 'SQL failed'};$out}}
 try{$jobs | Wait-Job | Receive-Job -ErrorAction Stop} finally {$jobs | Remove-Job -Force}
}
$tag=[guid]::NewGuid().ToString('N').Substring(0,10)
$rooms=@(Sql "INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) OUTPUT inserted.ma_phong VALUES('QA-$tag-A',1,'DANG_KINH_DOANH'),('QA-$tag-B',1,'DANG_KINH_DOANH');")
$orders=@(Sql "DECLARE @ids TABLE(id int); INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) OUTPUT inserted.ma_don INTO @ids VALUES(1,1,'20990610','20990612'),(2,1,'20990610','20990612'),(1,1,'20990620','20990622'); SELECT id FROM @ids ORDER BY id;")
$p=[int]$rooms[0];$p2=[int]$rooms[1];$a=[int]$orders[0];$b=[int]$orders[1];$c=[int]$orders[2]
Race "EXEC dbo.usp_TV2_GiuPhong $a,$p,1" "EXEC dbo.usp_TV2_GiuPhong $b,$p,1"
Sql "IF (SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG WHERE ma_phong=$p AND ma_don IN($a,$b) AND ly_do_ket_thuc IS NULL)<>1 THROW 55999,'room race',1; PRINT 'PASS one hold for room';"
Race "EXEC dbo.usp_TV2_GiuPhong $c,$p,1" "EXEC dbo.usp_TV2_GiuPhong $c,$p2,1"
Sql "IF (SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG WHERE ma_don=$c AND ly_do_ket_thuc IS NULL)<>1 THROW 55999,'order race',1; PRINT 'PASS one hold for order';"
$v=[int]((Sql "INSERT dbo.VAT_TU(ten_vat_tu,don_vi_tinh,co_tinh_phi,trang_thai) OUTPUT inserted.ma_vat_tu VALUES('QA-$tag','unit',0,'HOAT_DONG')") -join '').Trim()
Sql "EXEC dbo.usp_BR_NhapXuatKho $v,'NHAP',1,'QA-$tag',2"
Race "EXEC dbo.usp_BR_NhapXuatKho $v,'XUAT',1,'QA-$tag-A',2" "EXEC dbo.usp_BR_NhapXuatKho $v,'XUAT',1,'QA-$tag-B',2"
Sql "IF (SELECT so_luong_ton FROM dbo.VAT_TU WHERE ma_vat_tu=$v)<>0 OR (SELECT COUNT(*) FROM dbo.CHI_TIET_CHUNG_TU_KHO WHERE ma_vat_tu=$v)<>2 THROW 55999,'stock race',1; PRINT 'PASS one issue, zero stock';"
