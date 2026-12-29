BeforeAll {
    . "$PSScriptRoot/Get-AppRegistration.ps1"
}

Describe 'Get-AppRegistration' {
    BeforeEach {
        Mock Get-MgApplication {
            [pscustomobject]@{ DisplayName = 'Fake App 1'; AppId = 'app-1'; Id = 'object-1'; CreatedDateTime = [datetime]'2026-01-01'; Notes = 'extra' }
            [pscustomobject]@{ DisplayName = 'Fake App 2'; AppId = 'app-2'; Id = 'object-2'; CreatedDateTime = [datetime]'2026-01-02'; Notes = 'extra' }
        }
    }

    It 'returns every app' {
        $apps = Get-AppRegistration

        $apps.Count | Should -Be 2
    }

    It 'returns only the four fields we use' {
        $apps = Get-AppRegistration

        $apps[0].PSObject.Properties.Name | Should -Be 'DisplayName', 'AppId', 'Id', 'CreatedDateTime', 'PasswordCredentials', 'KeyCredentials'
    }

    It 'asks Graph for every page' {
        Get-AppRegistration

        Should -Invoke Get-MgApplication -Times 1 -Exactly -ParameterFilter { $All }
    }
}
