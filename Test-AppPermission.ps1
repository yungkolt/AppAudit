function Test-AppPermission {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)] $App,
        [Parameter(Mandatory)] $HighRisk
    )

    process {
        foreach ($risk in $HighRisk) {
            if ($risk.Permission -in $App.GrantedPermissions) {
                [pscustomobject]@{
                    AppName = $App.DisplayName
                    AppId   = $App.AppId
                    Check   = 'Permissions'
                    Reason  = "$($risk.Permission): $($risk.Reason)"
                }
            }
        }
    }
}
