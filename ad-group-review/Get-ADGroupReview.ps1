[CmdletBinding()]
param(
    [Parameter()]
    [string] $InputPath = (Join-Path $PSScriptRoot 'sample-memberships.csv'),

    [Parameter()]
    [string] $OutputDirectory = (Join-Path $PSScriptRoot 'output')
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) {
    throw "Input CSV not found: $InputPath"
}

$rows = @(Import-Csv -LiteralPath $InputPath)
$requiredColumns = @('GroupName', 'MemberName', 'MemberType', 'AccountEnabled', 'IsPrivilegedGroup')
$actualColumns = @($rows | Select-Object -First 1 | ForEach-Object { $_.PSObject.Properties.Name })
$missingColumns = @($requiredColumns | Where-Object { $_ -notin $actualColumns })
if ($missingColumns.Count -gt 0) {
    throw "Input CSV is missing required columns: $($missingColumns -join ', ')"
}

$review = foreach ($row in $rows) {
    if ([string] $row.AccountEnabled -notin @('True', 'False')) {
        throw "AccountEnabled must be True or False for '$($row.MemberName)'."
    }
    if ([string] $row.IsPrivilegedGroup -notin @('True', 'False')) {
        throw "IsPrivilegedGroup must be True or False for '$($row.GroupName)'."
    }

    $flags = [System.Collections.Generic.List[string]]::new()
    if ([string] $row.AccountEnabled -eq 'False') {
        $flags.Add('Disabled account in group - owner review')
    }
    if ([string] $row.IsPrivilegedGroup -eq 'True') {
        $flags.Add('Privileged group - confirm business need and owner')
    }

    [pscustomobject]@{
        GroupName          = [string] $row.GroupName
        MemberName         = [string] $row.MemberName
        MemberType         = [string] $row.MemberType
        AccountEnabled     = [string] $row.AccountEnabled
        IsPrivilegedGroup  = [string] $row.IsPrivilegedGroup
        ReviewFlags        = $flags -join '; '
        ReviewStatus       = if ($flags.Count -gt 0) { 'Review' } else { 'No demo flag' }
    }
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$outputPath = Join-Path $OutputDirectory 'group-membership-review.csv'
if (@($review).Count -gt 0) {
    $review | Export-Csv -LiteralPath $outputPath -NoTypeInformation -Encoding utf8
} else {
    'GroupName,MemberName,MemberType,AccountEnabled,IsPrivilegedGroup,ReviewFlags,ReviewStatus' |
        Set-Content -LiteralPath $outputPath -Encoding utf8
}

[pscustomobject]@{ MembershipRows = $rows.Count; ReviewRows = @($review | Where-Object ReviewStatus -eq 'Review').Count; Report = $outputPath }

