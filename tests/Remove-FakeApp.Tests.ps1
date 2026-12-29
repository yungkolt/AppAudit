BeforeAll {
    . "$PSScriptRoot/../test-tenant/Remove-FakeApp.ps1"
}

Describe 'Remove-FakeApp' {
    BeforeEach {
        Mock Get-MgApplication {
            [pscustomobject]@{ Id = 'fake'; DisplayName = 'AuditTest-Example'; Tags = @('AppAuditFake') }
            [pscustomobject]@{ Id = 'real'; DisplayName = 'Payroll'; Tags = @() }
            [pscustomobject]@{ Id = 'prefix-only'; DisplayName = 'AuditTest-Real'; Tags = @() }
            [pscustomobject]@{ Id = 'tag-only'; DisplayName = 'Payroll Copy'; Tags = @('AppAuditFake') }
        }
        Mock Remove-MgApplication { }
    }

    It 'deletes only the app that has both the prefix and the tag' {
        Remove-FakeApp -Confirm:$false

        Should -Invoke Remove-MgApplication -Times 1 -Exactly
        Should -Invoke Remove-MgApplication -Times 1 -Exactly -ParameterFilter { $ApplicationId -eq 'fake' }
    }

    It 'deletes nothing with -WhatIf' {
        Remove-FakeApp -WhatIf

        Should -Invoke Remove-MgApplication -Times 0 -Exactly
    }
}
