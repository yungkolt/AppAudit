function Connect-AuditTenant {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $ClientId,
        [Parameter(Mandatory)] [string] $TenantId
    )
    $required = 'Application.Read.All', 'User.Read.All'

    Connect-MgGraph -ClientId $ClientId -TenantId $TenantId -Scopes $required -ContextScope Process -NoWelcome -ErrorAction Stop
    $context = Get-MgContext

    $missing = $required | Where-Object { $_ -notin $context.Scopes }
    if ($missing) {
        throw "$($missing -join ', ') was not granted. Check the API permissions and admin consent on the app registration."
    }

    $expected = @('openid', 'profile', 'email') + $required
    $unexpected = $context.Scopes | Where-Object { $_ -notin $expected }
    if ($unexpected) {
        Write-Warning "Unexpected permissions: $($unexpected -join ', ')"
    }
    $context.Scopes
}
