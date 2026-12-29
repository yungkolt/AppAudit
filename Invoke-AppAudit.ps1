[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $ClientId,
    [Parameter(Mandatory)] [string] $TenantId,
    [string] $Folder = "$PSScriptRoot/reports"
)

. "$PSScriptRoot/Connect-AuditTenant.ps1"
. "$PSScriptRoot/Get-AppOwner.ps1"
. "$PSScriptRoot/Get-GrantedPermission.ps1"
. "$PSScriptRoot/Get-AppRegistration.ps1"
. "$PSScriptRoot/Test-AppCredential.ps1"
. "$PSScriptRoot/Test-AppOwner.ps1"
. "$PSScriptRoot/Test-AppPermission.ps1"
. "$PSScriptRoot/Get-AppScore.ps1"
. "$PSScriptRoot/Export-AuditReport.ps1"

# Collect
Connect-AuditTenant -ClientId $ClientId -TenantId $TenantId | Out-Null
$apps = @(Get-AppRegistration)

# Check
$highRisk = Import-Csv "$PSScriptRoot/HighRiskPermissions.csv"
$findings = @($apps | Test-AppCredential) + @($apps | Test-AppOwner) + @($apps | Test-AppPermission -HighRisk $highRisk)

# Score
$scores = @(Get-AppScore -Finding $findings)

# Report
Export-AuditReport -Score $scores -AppCount $apps.Count -Folder $Folder
"Checked $($apps.Count) app registrations. $($scores.Count) have at least one problem."
$scores | Format-Table Score, AppName, @{ n = 'Reasons'; e = { $_.Reasons -join '; ' } } -Wrap
"Full report: $(Join-Path $Folder 'report.html')"

