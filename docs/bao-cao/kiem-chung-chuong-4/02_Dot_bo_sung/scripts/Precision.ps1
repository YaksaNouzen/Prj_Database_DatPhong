
$original=Get-Content -Raw -Encoding UTF8 database/triggers/tests/QA_ChuyenPhongGoi.sql
$marker=" EXEC dbo.usp_BR_ChanBaoTri @d,@den,N'QA package conflict',2,@ph,NULL;"
$split=$original.IndexOf($marker,[StringComparison]::Ordinal)
if($split -lt 0){throw 'Source marker missing'}
$probe=@'

DECLARE @wall datetime2(7), @before datetime2(7), @after datetime2(7), @moveBefore datetime2(7), @moveAfter datetime2(7), @recorded datetime2(7), @err int=0;
-- Chờ pha đồng hồ thật để quan sát cả trường hợp làm tròn lên.
SET @wall=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
WHILE DATEPART(millisecond,@wall) NOT BETWEEN 650 AND 730
BEGIN
 WAITFOR DELAY '00:00:00.012';
 SET @wall=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
END;
SET @before=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
EXEC dbo.usp_BR_ChanBaoTri @d,@den,N'QA maintenance precision',2,@ph,NULL;
SET @after=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
SELECT @recorded=luc_lap FROM dbo.v3_VAN_HANH_PHONG WHERE ma_phong=@ph AND ghi_chu=N'QA maintenance precision';
IF DB_NAME() LIKE '%Wait' WAITFOR DELAY '00:00:02';
SET @moveBefore=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
BEGIN TRY
 EXEC dbo.usp_BR_ChuyenPhong @pa,1;
END TRY
BEGIN CATCH
 SET @err=ERROR_NUMBER();
END CATCH;
SET @moveAfter=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
SELECT @@SPID AS spid,@before AS create_start,@after AS create_end,@recorded AS stored_luc_lap,@moveBefore AS move_start,@moveAfter AS move_end,@err AS move_error;
SELECT m.label, m.at_time, CASE WHEN EXISTS(
 SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hang,@d,@den,m.at_time,NULL) p WHERE p.ma_phong=@ph
) THEN 1 ELSE 0 END AS room_free
FROM (VALUES('one_ms_before',DATEADD(millisecond,-1,@recorded)),('stored_time',@recorded)) m(label,at_time);
SELECT ma_phuong_an,ket_qua_ap_dung,luc_xu_ly FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phuong_an=@pa;
SELECT ma_don,ma_phong,ma_chang FROM dbo.v_TV2_PhongDangO WHERE ma_don=@don;
SELECT h.ma_hoa_don_phong,h.ma_chang FROM dbo.HOA_DON_PHONG h WHERE h.ma_chang=@cu;
SELECT v.ma_phieu_vh,v.loai_phieu,v.trang_thai,v.ma_phong_dich,v.luc_lap
FROM dbo.v3_VAN_HANH_PHONG v
WHERE v.ma_phong_dich=@ph OR (v.ma_phong=@ph AND v.ghi_chu=N'QA maintenance precision');
IF @err<>55306 THROW 55999,'Expected maintenance rejection 55306',1;
IF EXISTS(SELECT 1 FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phuong_an=@pa AND ket_qua_ap_dung IS NOT NULL)
 OR EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_don=@don AND ma_phong=@ph)
 THROW 55999,'Unexpected committed move after rejection',1;
PRINT 'PASS maintenance block rejected and room stayed unchanged';

'@
$file=Join-Path $env:TEMP ('HotelPrecision'+[guid]::NewGuid().ToString('N')+'.sql')
[IO.File]::WriteAllText($file,$original.Substring(0,$split)+$probe,[Text.UTF8Encoding]::new($false))
Invoke-HotelFixture 'PrecisionNow' $file
Invoke-HotelFixture 'PrecisionWait' $file
