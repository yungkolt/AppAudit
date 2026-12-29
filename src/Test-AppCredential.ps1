function Test-AppCredential {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)] $App,
        [int] $WarningDays = 30
    )

    process {
        $now = (Get-Date).ToUniversalTime()
        $credentials = @(
            $App.PasswordCredentials | Where-Object { $_ } | Select-Object EndDateTime, @{ n = 'Type'; e = { 'Secret' } }
            $App.KeyCredentials | Where-Object { $_ } | Select-Object EndDateTime, @{ n = 'Type'; e = { 'Certificate' } }
        )

        foreach ($credential in $credentials) {
            $end = $credential.EndDateTime.ToUniversalTime()

            if ($end -le $now) {
                $reason = "$($credential.Type) expired on $($end.ToString('yyyy-MM-dd'))"
            }
            elseif ($end -le $now.AddDays($WarningDays)) {
                $reason = "$($credential.Type) expires on $($end.ToString('yyyy-MM-dd'))"
            }
            else {
                continue
            }

            [pscustomobject]@{
                AppName = $App.DisplayName
                AppId   = $App.AppId
                Check   = 'Credentials'
                Reason  = $reason
            }
        }
    }
}
