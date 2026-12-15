
$original=Get-Content -Raw -Encoding UTF8 database/triggers/tests/QA_ChuyenPhongGoi.sql
$needle="EXEC dbo.usp_BR_ChanBaoTri @d,@den,N'QA package conflict',2,@ph,NULL;"
if (($original.Split([string[]]@($needle),[StringSplitOptions]::None)).Count -ne 2) { throw 'Unexpected script' }
$variant=$original.Replace($needle,$needle+[Environment]::NewLine+" WAITFOR DELAY '00:00:02';")
$file=Join-Path $env:TEMP ('HotelMoveWait'+[guid]::NewGuid().ToString('N')+'.sql')
[IO.File]::WriteAllText($file,$variant,[Text.UTF8Encoding]::new($false))
Invoke-HotelFixture 'MoveWait' $file
