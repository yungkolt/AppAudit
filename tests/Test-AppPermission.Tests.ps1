BeforeAll {
    . "$PSScriptRoot/../src/Test-AppPermission.ps1"

    $highRisk = Import-Csv "$PSScriptRoot/../src/HighRiskPermissions.csv"
}

Describe 'Test-AppPermission' {
    It 'flags a high-risk permission and says why' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; GrantedPermissions = @('Mail.Read') }

        ($app | Test-AppPermission -HighRisk $highRisk).Reason | Should -Be 'Mail.Read: Can read every mailbox'
    }

    It 'gives one finding for each high-risk permission' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; GrantedPermissions = @('Mail.Read', 'Mail.Send') }

        @($app | Test-AppPermission -HighRisk $highRisk).Count | Should -Be 2
    }

    It 'does not flag a permission that is not on the list' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; GrantedPermissions = @('User.Read.All') }

        $app | Test-AppPermission -HighRisk $highRisk | Should -BeNullOrEmpty
    }

    It 'does not flag an app with nothing granted' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; GrantedPermissions = @() }

        $app | Test-AppPermission -HighRisk $highRisk | Should -BeNullOrEmpty
    }
}

Describe 'HighRiskPermissions.csv' {
    It 'gives a reason for every permission' {
        $highRisk | Where-Object { -not $_.Reason } | Should -BeNullOrEmpty
    }
}

