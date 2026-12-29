BeforeAll {
    . "$PSScriptRoot/../src/Test-AppCredential.ps1"

    $now = (Get-Date).ToUniversalTime()
    $expired = [pscustomobject]@{ EndDateTime = $now.AddDays(-1) }
    $expiring = [pscustomobject]@{ EndDateTime = $now.AddDays(10) }
    $healthy = [pscustomobject]@{ EndDateTime = $now.AddYears(1) }
}

Describe 'Test-AppCredential' {
    It 'flags an expired secret' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; PasswordCredentials = @($expired); KeyCredentials = @() }

        ($app | Test-AppCredential).Reason | Should -BeLike 'Secret expired on *'
    }

    It 'flags a secret that expires within 30 days' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; PasswordCredentials = @($expiring); KeyCredentials = @() }

        ($app | Test-AppCredential).Reason | Should -BeLike 'Secret expires on *'
    }

    It 'flags an expired certificate' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; PasswordCredentials = @(); KeyCredentials = @($expired) }

        ($app | Test-AppCredential).Reason | Should -BeLike 'Certificate expired on *'
    }

    It 'flags only the old secret when a healthy one exists too' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; PasswordCredentials = @($expired, $healthy); KeyCredentials = @() }

        @($app | Test-AppCredential).Count | Should -Be 1
    }

    It 'does not flag a healthy secret' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; PasswordCredentials = @($healthy); KeyCredentials = @() }

        $app | Test-AppCredential | Should -BeNullOrEmpty
    }

    It 'does not flag an app with no credentials' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; PasswordCredentials = @(); KeyCredentials = @() }

        $app | Test-AppCredential | Should -BeNullOrEmpty
    }
}
