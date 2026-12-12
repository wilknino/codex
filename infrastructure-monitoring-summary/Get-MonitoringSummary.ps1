[CmdletBinding()]
param(
    [Parameter()]
    [string] $InputPath = (Join-Path $PSScriptRoot 'sample-metrics.csv'),

    [Parameter()]
    [string] $OutputDirectory = (Join-Path $PSScriptRoot 'output'),

    [Parameter()]
    [ValidateRange(1, 100)]
    [int] $CpuThreshold = 85,

    [Parameter()]
    [ValidateRange(1, 100)]
    [int] $MemoryThreshold = 90,

    [Parameter()]
    [ValidateRange(1, 100)]
    [int] $DiskThreshold = 90
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) {
    throw "Input CSV not found: $InputPath"
}

$rows = @(Import-Csv -LiteralPath $InputPath)
$requiredColumns = @('HostName', 'SampleTimeUtc', 'CpuPercent', 'MemoryPercent', 'DiskUsedPercent')
$actualColumns = @($rows | Select-Object -First 1 | ForEach-Object { $_.PSObject.Properties.Name })
$missingColumns = @($requiredColumns | Where-Object { $_ -notin $actualColumns })
if ($missingColumns.Count -gt 0) {
    throw "Input CSV is missing required columns: $($missingColumns -join ', ')"
}

$exceptions = foreach ($row in $rows) {
    $cpu = 0.0; $memory = 0.0; $disk = 0.0
    if (-not [double]::TryParse([string] $row.CpuPercent, [ref] $cpu) -or $cpu -lt 0 -or $cpu -gt 100) {
        throw "CpuPercent must be between 0 and 100 for '$($row.HostName)'."
    }
    if (-not [double]::TryParse([string] $row.MemoryPercent, [ref] $memory) -or $memory -lt 0 -or $memory -gt 100) {
        throw "MemoryPercent must be between 0 and 100 for '$($row.HostName)'."
    }
    if (-not [double]::TryParse([string] $row.DiskUsedPercent, [ref] $disk) -or $disk -lt 0 -or $disk -gt 100) {
        throw "DiskUsedPercent must be between 0 and 100 for '$($row.HostName)'."
    }

    $flags = [System.Collections.Generic.List[string]]::new()
    if ($cpu -ge $CpuThreshold) { $flags.Add("CPU $cpu% >= $CpuThreshold%") }
    if ($memory -ge $MemoryThreshold) { $flags.Add("Memory $memory% >= $MemoryThreshold%") }
    if ($disk -ge $DiskThreshold) { $flags.Add("Disk $disk% >= $DiskThreshold%") }

    if ($flags.Count -gt 0) {
        [pscustomobject]@{
            HostName       = [string] $row.HostName
            SampleTimeUtc  = [string] $row.SampleTimeUtc
            CpuPercent     = $cpu
            MemoryPercent  = $memory
            DiskUsedPercent = $disk
            ExceptionFlags = $flags -join '; '
            ReviewStatus   = 'Operator review required'
        }
    }
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$outputPath = Join-Path $OutputDirectory 'monitoring-exceptions.csv'
if (@($exceptions).Count -gt 0) {
    $exceptions | Export-Csv -LiteralPath $outputPath -NoTypeInformation -Encoding utf8
} else {
    'HostName,SampleTimeUtc,CpuPercent,MemoryPercent,DiskUsedPercent,ExceptionFlags,ReviewStatus' |
        Set-Content -LiteralPath $outputPath -Encoding utf8
}

[pscustomobject]@{ SampleRows = $rows.Count; ExceptionHosts = @($exceptions | Select-Object -ExpandProperty HostName -Unique).Count; Report = $outputPath }

