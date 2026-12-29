[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $ClientId,
    [Parameter(Mandatory)] [string] $TenantId,
    [string] $Folder = "$PSScriptRoot/reports"
)

foreach ($file in Get-ChildItem "$PSScriptRoot/src/*.ps1") {
    . $file.FullName
}

# Collect
Connect-AuditTenant -ClientId $ClientId -TenantId $TenantId | Out-Null
$apps = @(Get-AppRegistration)

# Check
$highRisk = Import-Csv "$PSScriptRoot/src/HighRiskPermissions.csv"
$findings = @($apps | Test-AppCredential) + @($apps | Test-AppOwner) + @($apps | Test-AppPermission -HighRisk $highRisk)

# Score
$scores = @(Get-AppScore -Finding $findings)

# Report
Export-AuditReport -Score $scores -AppCount $apps.Count -Folder $Folder
"Checked $($apps.Count) app registrations. $($scores.Count) have at least one problem."
$scores | Format-Table Score, AppName, @{ n = 'Reasons'; e = { $_.Reasons -join '; ' } } -Wrap
"Full report: $(Join-Path $Folder 'report.html')"


