param(
    [Parameter(Mandatory)][string]$Server,
    [Parameter(Mandatory)][string]$Database,
    [Parameter(Mandatory)][ValidatePattern('^[a-z0-9_-]+$')][string]$Phase,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [ValidateRange(5, 50)][int]$Runs = 7,
    [ValidateSet('Q02','Q03','Q04')][string[]]$Ids = @('Q02','Q03','Q04')
)

$ErrorActionPreference = 'Stop'
if ($Database -notmatch '^HotelBooking_Seed_TV2_[A-Za-z0-9_]+$') {
    throw 'Chỉ đo trên DB thử HotelBooking_Seed_TV2_.'
}

$folder = New-Item -ItemType Directory -Force -Path $OutputDirectory
$source = Get-Content -LiteralPath (Join-Path $PSScriptRoot '002_truy_van_tv2.sql') -Raw -Encoding UTF8
$queries = @{}
foreach ($batch in [regex]::Split($source, '(?im)^[ \t]*GO[ \t]*\r?$')) {
    if ($batch -match '(?m)^-- (Q0[234]) ') { $queries[$Matches[1]] = $batch }
}
if ($queries.Count -ne 3) { throw 'Không tìm đủ ba khối truy vấn.' }

$connection = [System.Data.SqlClient.SqlConnection]::new(
    "Server=$Server;Database=$Database;Integrated Security=True;TrustServerCertificate=True;Application Name=HotelBooking TV2 Perf")
$messages = [System.Collections.Generic.List[string]]::new()
# GetNewClosure giữ đúng danh sách của phiên kể cả khi callback tới từ SqlClient.
$receive = [System.Data.SqlClient.SqlInfoMessageEventHandler]({
    param($sender, $eventArgs)
    foreach ($message in $eventArgs.Errors) { $messages.Add($message.Message) }
}.GetNewClosure())
$connection.add_InfoMessage($receive)
$utf8 = [Text.UTF8Encoding]::new($false)
$results = [System.Collections.Generic.List[object]]::new()
$writes = [System.Collections.Generic.List[string]]::new()
$expected = @{Q02=108; Q03=66; Q04=100}

try {
    $connection.Open()
    $command = $connection.CreateCommand()
    $command.CommandTimeout = 60
    $command.CommandText = @'
SET LANGUAGE us_english;
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SET STATISTICS XML ON;
'@
    [void]$command.ExecuteNonQuery()

    foreach ($id in $Ids) {
        $ref = $null
        for ($run = 0; $run -le $Runs; $run++) {
            $messages.Clear()
            $command.CommandText = $queries[$id]
            $rows = [System.Collections.Generic.List[string]]::new()
            $plan = $null
            $reader = $command.ExecuteReader()
            try {
                do {
                    while ($reader.Read()) {
                        if ($reader.FieldCount -eq 1 -and
                            ($reader.GetDataTypeName(0) -eq 'xml' -or $reader.GetName(0) -like '*Showplan*')) {
                            $plan = $reader.GetValue(0).ToString()
                            continue
                        }
                        $values = [object[]]::new($reader.FieldCount)
                        [void]$reader.GetValues($values)
                        if ($id -eq 'Q02' -and $values[1] -ceq 'Mẫu-001') { throw 'Q02 trả Mẫu-001 đang bị giữ.' }
                        $rows.Add((ConvertTo-Json -InputObject $values -Compress))
                    }
                } while ($reader.NextResult())
            } finally {
                $reader.Dispose()
            }
            if ($rows.Count -ne $expected[$id]) { throw "$id trả $($rows.Count) dòng, khác $($expected[$id])." }
            if ($plan -notmatch '<RunTimeCountersPerThread\b') { throw "Thiếu plan thực tế cho $id." }
            $rows.Sort([StringComparer]::Ordinal)
            $data = [string]::Join("`n", $rows)
            $sha = [Security.Cryptography.SHA256]::Create()
            try { $digest = ([BitConverter]::ToString($sha.ComputeHash($utf8.GetBytes($data)))).Replace('-', '') }
            finally { $sha.Dispose() }
            if ($run -eq 0) {
                $ref = $digest
                if ($Phase -eq 'before' -or $Phase -eq 'after') {
                    [IO.File]::WriteAllText((Join-Path $folder "$Phase-$id.rows.jsonl"), $data, $utf8)
                }
            } elseif ($digest -cne $ref) { throw "Dữ liệu $id thay đổi giữa các lượt." }

            if ($run -eq 1) {
                [IO.File]::WriteAllText((Join-Path $folder "$Phase-$id.sqlplan"), $plan, $utf8)
            }
            $stats = [string]::Join("`n", $messages)
            $time = [regex]::Matches($stats, 'SQL Server Execution Times:\s*CPU time = (\d+) ms,\s*elapsed time = (\d+) ms')
            if ($time.Count -eq 0) { throw "Thiếu thời gian thi hành cho $id lượt $run. $stats" }
            # DECLARE và IF có thể in thêm thời gian. SELECT cần đo là lệnh cuối của mỗi khối.
            $selectTime = $time[$time.Count - 1]
            $reads = [regex]::Matches($stats, '(?m)^Table ''([^'']+)''.*?logical reads (\d+)')
            if ($reads.Count -eq 0) { throw "Không nhận được STATISTICS IO cho $id." }
            $logical = 0
            foreach ($read in $reads) { $logical += [int]$read.Groups[2].Value }
            $writes.Add("=== $Phase $id run $run ===`n$stats`n")
            $results.Add([pscustomobject]@{
                Phase=$Phase; Query=$id; Run=$run; Warmup=($run -eq 0);
                ElapsedMs=[int]$selectTime.Groups[2].Value; CpuMs=[int]$selectTime.Groups[1].Value
                LogicalReads=$logical; Rows=$rows.Count; ResultSHA256=$digest
            })
        }
    }
} finally {
    $connection.Dispose()
}
$results | Export-Csv -LiteralPath (Join-Path $folder "$Phase-runs.csv") -Encoding UTF8 -NoTypeInformation
[IO.File]::WriteAllLines((Join-Path $folder "$Phase-messages.txt"), $writes, $utf8)
$results | Format-Table Phase,Query,Run,ElapsedMs,CpuMs,LogicalReads,Rows -AutoSize
