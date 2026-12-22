function Connect-AuditTenant {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $ClientId,
        [Parameter(Mandatory)] [string] $TenantId
    )
    Connect-MgGraph -ClientId $ClientId -TenantId $TenantId -Scopes 'Application.Read.All' -ContextScope Process -NoWelcome -ErrorAction Stop
$context = Get-MgContext
$context.Scopes
}
