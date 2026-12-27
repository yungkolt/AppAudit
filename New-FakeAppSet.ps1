function New-FakeAppSet {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $ActiveOwnerId,
        [Parameter(Mandatory)] [string] $DisabledOwnerId
    )

    $now = (Get-Date).ToUniversalTime()
    $expired = $now.AddMinutes(5)
    $soon = $now.AddDays(10)
    $healthy = $now.AddYears(1)

    $apps = @(
        @{ Name = '01-Healthy'; OwnerId = $ActiveOwnerId; SecretExpiry = $healthy }
        @{ Name = '02-ExpiredSecret'; OwnerId = $ActiveOwnerId; SecretExpiry = $expired }
        @{ Name = '03-ExpiringSecret'; OwnerId = $ActiveOwnerId; SecretExpiry = $soon }
        @{ Name = '04-OldAndNewSecret'; OwnerId = $ActiveOwnerId; SecretExpiry = $expired, $healthy }
        @{ Name = '05-MailRequested'; OwnerId = $ActiveOwnerId; MailRead = 'Requested' }
        @{ Name = '06-NoOwner'; SecretExpiry = $healthy }
        @{ Name = '07-DisabledOwner'; OwnerId = $DisabledOwnerId; SecretExpiry = $healthy }
        @{ Name = '08-MixedOwners'; OwnerId = $ActiveOwnerId, $DisabledOwnerId; SecretExpiry = $healthy }
        @{ Name = '09-MailGranted'; OwnerId = $ActiveOwnerId; SecretExpiry = $healthy; MailRead = 'Granted' }
        @{ Name = '10-Worst'; SecretExpiry = $expired; MailRead = 'Granted' }
    )

    foreach ($app in $apps) {
        New-FakeApp @app
    }
}
