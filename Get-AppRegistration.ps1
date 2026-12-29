function Get-AppRegistration {
    [CmdletBinding()]
    param()

    Get-MgApplication -All -Property 'id', 'appId', 'displayName', 'createdDateTime', 'passwordCredentials', 'keyCredentials' -ErrorAction Stop |
        Select-Object DisplayName, AppId, Id, CreatedDateTime, PasswordCredentials, KeyCredentials
}
