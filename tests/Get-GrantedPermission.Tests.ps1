BeforeAll {
    . "$PSScriptRoot/../src/Get-GrantedPermission.ps1"
}

Describe 'Get-GrantedPermission' {
    BeforeEach {
        Mock Get-MgServicePrincipal -ParameterFilter { $Filter } {
            [pscustomobject]@{ Id = 'graph'; AppRoles = @([pscustomobject]@{ Id = 'role-1'; Value = 'Mail.Read' }) }
        }
        Mock Get-MgServicePrincipal -ParameterFilter { $All } {
            [pscustomobject]@{ Id = 'sp-1'; AppId = 'app-1' }
            [pscustomobject]@{ Id = 'sp-2'; AppId = 'app-2' }
        }
        Mock Get-MgServicePrincipalAppRoleAssignedTo {
            [pscustomobject]@{ PrincipalId = 'sp-2'; PrincipalType = 'ServicePrincipal'; AppRoleId = 'role-1' }
            [pscustomobject]@{ PrincipalId = 'user-1'; PrincipalType = 'User'; AppRoleId = 'role-1' }
        }
    }

    It 'turns the IDs from Graph into an app ID and a permission name' {
        $granted = @(Get-GrantedPermission)

        $granted.Count | Should -Be 1
        $granted[0].AppId | Should -Be 'app-2'
        $granted[0].Permission | Should -Be 'Mail.Read'
    }
}

