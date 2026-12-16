
$ErrorActionPreference='Stop'
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
$sha=(git rev-parse HEAD).Trim()
$baseline='294d40d4ea7d5fcd1c4b53fdce06bc66f7c792d1'
git merge-base --is-ancestor $baseline HEAD
if($LASTEXITCODE -ne 0 -or (git --no-optional-locks status --porcelain)){throw 'Expected a clean checkout based on the QA baseline'}
git diff --quiet $baseline HEAD -- database
if($LASTEXITCODE -ne 0){throw 'Database scripts differ from the tested baseline'}
$flags=@('-S','.','-E','-C','-I','-b','-l','5','-f','65001','-W','-s','|')
& sqlcmd @flags -d master -Q "SET NOCOUNT ON; IF SERVERPROPERTY('InstanceName') IS NOT NULL THROW 55990,'Expected default instance',1; SELECT CAST(SERVERPROPERTY('ProductVersion') AS varchar(60)) AS engine_version, SYSDATETIMEOFFSET() AS observed_at;"
if($LASTEXITCODE -ne 0){throw 'Preflight failed'}

function Invoke-QAScript($db,$test){
 $wrapper=Join-Path $env:TEMP ('HotelQA'+[Guid]::NewGuid().ToString('N')+'.sql')
 $test=(Resolve-Path -LiteralPath $test).Path
 $lines=@("SET NOCOUNT ON; SELECT DB_NAME() AS db, @@SPID AS test_spid, SYSDATETIMEOFFSET() AS observed_at;",'GO',(':r "'+$test+'"'))
 [IO.File]::WriteAllLines($wrapper,$lines,[Text.UTF8Encoding]::new($false))
 & sqlcmd @flags -d $db -i $wrapper
}

function Invoke-HotelFixture($code,$test,$extra){
 $db='VanDap_Fixture_BR_Ch4QA_Work'+[Guid]::NewGuid().ToString('N').Substring(0,10)+$code
 Write-Output "CASE $code $sha $db"
 if($db -notmatch '^VanDap_Fixture_BR_Ch4QA_[A-Za-z0-9]+$'){throw 'Name guard'}
 & sqlcmd @flags -d master -Q "IF DB_ID(N'$db') IS NOT NULL THROW 55990,'Fixture already exists',1; CREATE DATABASE [$db];"
 if($LASTEXITCODE -ne 0){Write-Output 'SKIP create';return}
 foreach($file in @('database/van-dap/bo-ba/001_Luoc_Do_Chung.sql','database/van-dap/bo-ba/002_Du_Lieu_Mau.sql','database/van-dap/bo-ba/003_Nghiep_Vu_Chung.sql','database/triggers/000_Bao_Ve_Quy_Tac_Nghiep_Vu.sql')){
  $raw=& sqlcmd @flags -d $db -i $file
  if($LASTEXITCODE -ne 0){$raw | Select-Object -Last 10;Write-Output "SKIP install $file";return}
  Write-Output "Installed $file"
 }
 $cat="SET NOCOUNT ON; IF DB_NAME() <> '$db' THROW 55990,'Wrong fixture',1; DECLARE @t int=(SELECT COUNT(*) FROM sys.tables), @c int=(SELECT COUNT(*) FROM sys.columns c JOIN sys.tables t ON c.object_id=t.object_id), @f int=(SELECT COUNT(*) FROM sys.foreign_keys), @u int=(SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1); SELECT DB_NAME() AS db, @@SPID AS spid, @t AS tables, @c AS columns, @f AS fk, @u AS fk_disabled_or_untrusted; IF @t<>39 OR @c<>298 OR @f<>94 OR @u<>0 THROW 55990,'Unexpected catalog',1;"
 & sqlcmd @flags -d $db -Q $cat
 if($LASTEXITCODE -ne 0){Write-Output 'SKIP catalog';return}
 Invoke-QAScript $db $test
 $ec=$LASTEXITCODE
 Write-Output "SQLCMD_EXIT $ec"
 if($ec -eq 0 -and $extra){& sqlcmd @flags -d $db -Q $extra}
}
