BeforeAll {
    . "$PSScriptRoot/../test-tenant/New-FakeApp.ps1"
}

Describe 'New-FakeApp' {
    BeforeEach {
        Mock New-MgApplication { [pscustomobject]@{ DisplayName = $DisplayName; Id = 'object-1'; AppId = 'app-1' } }
        Mock Add-MgApplicationPassword { [pscustomobject]@{ SecretText = 'do-not-show' } }
        Mock New-MgApplicationOwnerByRef { }
        Mock Get-MgServicePrincipal { [pscustomobject]@{ Id = 'graph'; AppRoles = @([pscustomobject]@{ Id = 'role-1'; Value = 'Mail.Read' }) } }
        Mock Update-MgApplication { }
        Mock New-MgServicePrincipal { [pscustomobject]@{ Id = 'sp-1' } }
        Mock New-MgServicePrincipalAppRoleAssignment { }
    }

    It 'marks the app with the prefix and tag that cleanup looks for' {
        New-FakeApp -Name 'Example'

        Should -Invoke New-MgApplication -Times 1 -Exactly -ParameterFilter {
            $DisplayName -eq 'AuditTest-Example' -and $Tags -contains 'AppAuditFake'
        }
    }

    It 'adds one secret for each expiry date' {
        $now = Get-Date
        New-FakeApp -Name 'Example' -SecretExpiry $now.AddMinutes(5), $now.AddYears(1)

        Should -Invoke Add-MgApplicationPassword -Times 2 -Exactly
    }

    It 'adds one owner for each ID' {
        New-FakeApp -Name 'Example' -OwnerId 'user-1', 'user-2'

        Should -Invoke New-MgApplicationOwnerByRef -Times 2 -Exactly
    }

    It 'adds no secrets or owners when none are given' {
        New-FakeApp -Name 'Example'

        Should -Invoke Add-MgApplicationPassword -Times 0 -Exactly
        Should -Invoke New-MgApplicationOwnerByRef -Times 0 -Exactly
    }

    It 'never returns a secret value' {
        $result = New-FakeApp -Name 'Example' -SecretExpiry (Get-Date).AddYears(1)

        $result.PSObject.Properties.Name | Should -Be 'DisplayName', 'Id'
    }

    It 'requests Mail.Read without granting it' {
        New-FakeApp -Name 'Example' -MailRead 'Requested'

        Should -Invoke Update-MgApplication -Times 1 -Exactly
        Should -Invoke New-MgServicePrincipalAppRoleAssignment -Times 0 -Exactly
    }

    It 'grants Mail.Read when asked' {
        New-FakeApp -Name 'Example' -MailRead 'Granted'

        Should -Invoke New-MgServicePrincipalAppRoleAssignment -Times 1 -Exactly
    }
}
