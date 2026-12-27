function New-FakeApp {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [datetime[]] $SecretExpiry,
        [string[]] $OwnerId, 
        [ValidateSet('None', 'Requested', 'Granted')] 
        [string] $MailRead = 'None'
    )

    $app = New-MgApplication -DisplayName "AuditTest-$Name" -Tags 'AppAuditFake' -ErrorAction Stop

    foreach ($expiry in $SecretExpiry) {
        $secret = @{ displayName = 'Fake secret'; endDateTime = $expiry }
        Add-MgApplicationPassword -ApplicationId $app.Id -PasswordCredential $secret -ErrorAction Stop | Out-Null
    }

    foreach ($owner in $OwnerId) {
        $reference = @{ '@odata.id' = "https://graph.microsoft.com/v1.0/directoryObjects/$owner" }
        New-MgApplicationOwnerByRef -ApplicationId $app.Id -BodyParameter $reference -ErrorAction Stop
    }
        if ($MailRead -ne 'None') {
        $graphAppId = '00000003-0000-0000-c000-000000000000'
        $graph = Get-MgServicePrincipal -Filter "appId eq '$graphAppId'" -ErrorAction Stop
        $role = $graph.AppRoles | Where-Object { $_.Value -eq 'Mail.Read' }

        $request = @{ resourceAppId = $graphAppId; resourceAccess = @(@{ id = $role.Id; type = 'Role' }) }
        Update-MgApplication -ApplicationId $app.Id -RequiredResourceAccess $request -ErrorAction Stop | Out-Null
    }

        if ($MailRead -eq 'Granted') {
        $servicePrincipal = New-MgServicePrincipal -AppId $app.AppId -ErrorAction Stop
        New-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $servicePrincipal.Id -PrincipalId $servicePrincipal.Id -ResourceId $graph.Id -AppRoleId $role.Id -ErrorAction Stop | Out-Null
    }

    $app | Select-Object DisplayName, Id
}
