BeforeAll {
    . "$PSScriptRoot/../test-tenant/New-FakeApp.ps1"
    . "$PSScriptRoot/../test-tenant/New-FakeAppSet.ps1"
}

Describe 'New-FakeAppSet' {
    BeforeEach {
        Mock New-FakeApp { }
        New-FakeAppSet -ActiveOwnerId 'active' -DisabledOwnerId 'disabled'
    }

    It 'creates 10 apps' {
        Should -Invoke New-FakeApp -Times 10 -Exactly
    }

    It 'gives app 8 both owners' {
        Should -Invoke New-FakeApp -Times 1 -Exactly -ParameterFilter {
            $Name -eq '08-MixedOwners' -and $OwnerId -contains 'active' -and $OwnerId -contains 'disabled'
        }
    }

    It 'gives app 10 no owner, a secret about to expire and granted Mail.Read' {
        Should -Invoke New-FakeApp -Times 1 -Exactly -ParameterFilter {
            $Name -eq '10-Worst' -and -not $OwnerId -and $MailRead -eq 'Granted' -and
            $SecretExpiry.Count -eq 1 -and $SecretExpiry[0] -lt (Get-Date).ToUniversalTime().AddMinutes(6)
        }
    }
}
