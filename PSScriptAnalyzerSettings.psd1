@{
    Severity     = 'Error', 'Warning'
    ExcludeRules = @(
        # Pester sets variables in BeforeAll and uses them in other blocks, which this rule can't see.
        'PSUseDeclaredVarsMoreThanAssignments'
        # New-FakeApp and New-FakeAppSet only ever run in a test tenant. Remove-FakeApp does support -WhatIf.
        'PSUseShouldProcessForStateChangingFunctions'
    )
}
