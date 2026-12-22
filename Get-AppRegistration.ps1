function Get-AppRegistration {
    [CmdletBinding()]
    param()

    Get-MgApplication -All -Property 'id', 'appId', 'displayName', 'createdDateTime' -ErrorAction Stop |
        Select-Object DisplayName, AppId, Id, CreatedDateTime
}
