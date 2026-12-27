function New-FakeApp {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [datetime[]] $SecretExpiry,
        [string[]] $OwnerId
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
    $app | Select-Object DisplayName, Id
}
