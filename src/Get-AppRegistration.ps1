function Get-AppRegistration {
    [CmdletBinding()]
    param()

    $apps = Get-MgApplication -All -Property 'id', 'appId', 'displayName', 'createdDateTime', 'passwordCredentials', 'keyCredentials' -ErrorAction Stop
    $granted = Get-GrantedPermission

    foreach ($app in $apps) {
        [pscustomobject]@{
            DisplayName         = $app.DisplayName
            AppId               = $app.AppId
            Id                  = $app.Id
            CreatedDateTime     = $app.CreatedDateTime
            PasswordCredentials = $app.PasswordCredentials
            KeyCredentials      = $app.KeyCredentials
            Owners              = @(Get-AppOwner -ApplicationId $app.Id)
            GrantedPermissions  = @($granted | Where-Object { $_.AppId -eq $app.AppId } | ForEach-Object { $_.Permission })
        }
    }
}

