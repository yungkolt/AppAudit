BeforeAll {
    . "$PSScriptRoot/../src/Connect-AuditTenant.ps1"
    Mock Connect-MgGraph { }
    $fakeIds = @{ ClientId = 'fake-client'; TenantId = 'fake-tenant' }
}

Describe 'Connect-AuditTenant' {
    It 'gives no warning when only expected permissions are present' {
        Mock Get-MgContext { [pscustomobject]@{ Scopes = 'openid', 'profile', 'email', 'Application.Read.All', 'User.Read.All' } }

        Connect-AuditTenant @fakeIds -WarningVariable warnings -WarningAction SilentlyContinue

        $warnings | Should -BeNullOrEmpty
    }

    It 'warns and names an unexpected permission' {
        Mock Get-MgContext { [pscustomobject]@{ Scopes = 'Application.Read.All', 'User.Read.All', 'Application.ReadWrite.All' } }

        Connect-AuditTenant @fakeIds -WarningVariable warnings -WarningAction SilentlyContinue

        $warnings | Should -BeLike '*Application.ReadWrite.All*'
    }

    It 'stops when Application.Read.All is missing' {
        Mock Get-MgContext { [pscustomobject]@{ Scopes = 'openid', 'User.Read.All' } }

        { Connect-AuditTenant @fakeIds } | Should -Throw 'Application.Read.All was not granted*'
    }

    It 'stops when User.Read.All is missing' {
        Mock Get-MgContext { [pscustomobject]@{ Scopes = 'openid', 'Application.Read.All' } }

        { Connect-AuditTenant @fakeIds } | Should -Throw 'User.Read.All was not granted*'
    }
}

