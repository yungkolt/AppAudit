function Get-GrantedPermission {
    [CmdletBinding()]
    param()

    $graph = Get-MgServicePrincipal -Filter "appId eq '00000003-0000-0000-c000-000000000000'" -ErrorAction Stop

    $permissionNames = @{}
    foreach ($role in $graph.AppRoles) {
        $permissionNames[[string]$role.Id] = $role.Value
    }

    $appIds = @{}
    foreach ($servicePrincipal in Get-MgServicePrincipal -All -Property 'id', 'appId' -ErrorAction Stop) {
        $appIds[[string]$servicePrincipal.Id] = $servicePrincipal.AppId
    }

    $assignments = Get-MgServicePrincipalAppRoleAssignedTo -ServicePrincipalId $graph.Id -All -ErrorAction Stop |
        Where-Object { $_.PrincipalType -eq 'ServicePrincipal' }

    foreach ($assignment in $assignments) {
        [pscustomobject]@{
            AppId      = $appIds[[string]$assignment.PrincipalId]
            Permission = $permissionNames[[string]$assignment.AppRoleId]
        }
    }
}

