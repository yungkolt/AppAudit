BeforeAll {
    . "$PSScriptRoot/../src/Test-AppOwner.ps1"

    $active = [pscustomobject]@{ Id = 'user-1'; Name = 'Active User'; Enabled = $true }
    $disabled = [pscustomobject]@{ Id = 'user-2'; Name = 'Disabled User'; Enabled = $false }
}

Describe 'Test-AppOwner' {
    It 'flags an app with no owner' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; Owners = @() }

        ($app | Test-AppOwner).Reason | Should -Be 'No owner'
    }

    It 'flags an app with only a disabled owner' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; Owners = @($disabled) }

        ($app | Test-AppOwner).Reason | Should -Be 'Only disabled owners'
    }

    It 'does not flag an app with one active and one disabled owner' {
        $app = [pscustomobject]@{ DisplayName = 'Example'; AppId = 'app-1'; Owners = @($disabled, $active) }

        $app | Test-AppOwner | Should -BeNullOrEmpty
    }

    It 'checks every app sent through the pipe' {
        $good = [pscustomobject]@{ DisplayName = 'Good'; AppId = 'app-1'; Owners = @($active) }
        $bad = [pscustomobject]@{ DisplayName = 'Bad'; AppId = 'app-2'; Owners = @() }

        ($good, $bad | Test-AppOwner).AppName | Should -Be 'Bad'
    }
}

