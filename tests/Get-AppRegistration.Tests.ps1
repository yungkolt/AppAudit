BeforeAll {
    . "$PSScriptRoot/../src/Get-AppOwner.ps1"
    . "$PSScriptRoot/../src/Get-GrantedPermission.ps1"
    . "$PSScriptRoot/../src/Get-AppRegistration.ps1"
}

Describe 'Get-AppRegistration' {
    BeforeEach {
        Mock Get-MgApplication {
            [pscustomobject]@{ DisplayName = 'Fake App 1'; AppId = 'app-1'; Id = 'object-1'; CreatedDateTime = [datetime]'2026-01-01'; Notes = 'extra' }
            [pscustomobject]@{ DisplayName = 'Fake App 2'; AppId = 'app-2'; Id = 'object-2'; CreatedDateTime = [datetime]'2026-01-02'; Notes = 'extra' }
        }
        Mock Get-MgApplicationOwner {
            [pscustomobject]@{ Id = 'user-1'; AdditionalProperties = @{ displayName = 'Example User'; accountEnabled = $false } }
        }
        Mock Get-GrantedPermission { [pscustomobject]@{ AppId = 'app-2'; Permission = 'Mail.Read' } }
    }

    It 'returns every app' {
        $apps = Get-AppRegistration

        $apps.Count | Should -Be 2
    }

    It 'returns only the fields we use' {
        $apps = Get-AppRegistration

        $apps[0].PSObject.Properties.Name | Should -Be 'DisplayName', 'AppId', 'Id', 'CreatedDateTime', 'PasswordCredentials', 'KeyCredentials', 'Owners', 'GrantedPermissions'
    }

    It 'asks Graph for every page' {
        Get-AppRegistration

        Should -Invoke Get-MgApplication -Times 1 -Exactly -ParameterFilter { $All }
    }

    It 'records whether each owner is enabled' {
        $apps = Get-AppRegistration

        $apps[0].Owners[0].Name | Should -Be 'Example User'
        $apps[0].Owners[0].Enabled | Should -Be $false
    }

    It 'stops if owners cannot be read' {
        Mock Get-MgApplicationOwner { throw 'Graph error' }

        { Get-AppRegistration } | Should -Throw 'Graph error'
    }

    It 'gives each app only its own granted permissions' {
        $apps = Get-AppRegistration

        $apps[0].GrantedPermissions.Count | Should -Be 0
        $apps[1].GrantedPermissions | Should -Be 'Mail.Read'
    }
}

