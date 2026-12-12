[CmdletBinding()]
param(
    [Parameter()]
    [string] $InputPath = (Join-Path $PSScriptRoot 'sample-users.csv'),

    [Parameter()]
    [string] $OutputDirectory = (Join-Path $PSScriptRoot 'output')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) {
    throw "Input CSV not found: $InputPath"
}

$rows = @(Import-Csv -LiteralPath $InputPath)
$requiredColumns = @('UserPrincipalName', 'DisplayName', 'AccountEnabled', 'Licenses')
$actualColumns = @($rows | Select-Object -First 1 | ForEach-Object { $_.PSObject.Properties.Name })
$missingColumns = @($requiredColumns | Where-Object { $_ -notin $actualColumns })
if ($missingColumns.Count -gt 0) {
    throw "Input CSV is missing required columns: $($missingColumns -join ', ')"
}

$detail = foreach ($row in $rows) {
    $enabledValue = [string] $row.AccountEnabled
    if ($enabledValue -notin @('True', 'False')) {
        throw "AccountEnabled must be True or False for '$($row.UserPrincipalName)'."
    }

    $assignedSkus = @(
        ([string] $row.Licenses -split ';' |
            ForEach-Object { $_.Trim() } |
            Where-Object { $_.Length -gt 0 } |
            Sort-Object -Unique)
    )

    foreach ($sku in $assignedSkus) {
        [pscustomobject]@{
            UserPrincipalName = [string] $row.UserPrincipalName
            DisplayName       = [string] $row.DisplayName
            AccountEnabled    = $enabledValue
            LicenseSku        = $sku
            ReviewFlag        = if ($enabledValue -eq 'False') { 'Review disabled account with assigned license' } else { '' }
        }
    }
}

$summary = foreach ($group in ($detail | Group-Object -Property LicenseSku | Sort-Object Name)) {
    $disabledCount = @($group.Group | Where-Object AccountEnabled -eq 'False').Count
    [pscustomobject]@{
        LicenseSku                    = $group.Name
        AssignedUserCount             = $group.Count
        AssignedToDisabledAccountCount = $disabledCount
        ReviewRequired                = if ($disabledCount -gt 0) { 'Yes - owner review' } else { 'No disabled assignments found' }
    }
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$summaryPath = Join-Path $OutputDirectory 'license-summary.csv'
$detailPath = Join-Path $OutputDirectory 'user-license-detail.csv'

if (@($summary).Count -gt 0) {
    $summary | Export-Csv -LiteralPath $summaryPath -NoTypeInformation -Encoding utf8
} else {
    'LicenseSku,AssignedUserCount,AssignedToDisabledAccountCount,ReviewRequired' |
        Set-Content -LiteralPath $summaryPath -Encoding utf8
}

if (@($detail).Count -gt 0) {
    $detail | Export-Csv -LiteralPath $detailPath -NoTypeInformation -Encoding utf8
} else {
    'UserPrincipalName,DisplayName,AccountEnabled,LicenseSku,ReviewFlag' |
        Set-Content -LiteralPath $detailPath -Encoding utf8
}

[pscustomobject]@{
    InputRows       = $rows.Count
    LicenseSkus     = @($summary).Count
    AssignmentRows  = @($detail).Count
    SummaryReport   = $summaryPath
    DetailReport    = $detailPath
}

