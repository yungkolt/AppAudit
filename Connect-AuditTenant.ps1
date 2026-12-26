function Connect-AuditTenant {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $ClientId,
        [Parameter(Mandatory)] [string] $TenantId
    )
    Connect-MgGraph -ClientId $ClientId -TenantId $TenantId -Scopes 'Application.Read.All' -ContextScope Process -NoWelcome -ErrorAction Stop
    $context = Get-MgContext
    if ('Application.Read.All' -notin $context.Scopes) {
        throw 'Application.Read.All was not granted. Check the API permissions and admin consent on the app registration.'
    }
    $expected = 'openid', 'profile', 'email', 'Application.Read.All'
    $unexpected = $context.Scopes | Where-Object { $_ -notin $expected }
    if ($unexpected) {
        Write-Warning "Unexpected permissions: $($unexpected -join ', ')"
    }
    $context.Scopes
}
