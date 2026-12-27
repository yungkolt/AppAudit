function Remove-FakeApp {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param()

    $fakes = Get-MgApplication -All -Property 'id', 'displayName', 'tags' -ErrorAction Stop |
        Where-Object { $_.DisplayName -like 'AuditTest-*' -and $_.Tags -contains 'AppAuditFake' }

    foreach ($fake in $fakes) {
        if ($PSCmdlet.ShouldProcess($fake.DisplayName, 'Delete app registration')) {
            Remove-MgApplication -ApplicationId $fake.Id -ErrorAction Stop
            "Deleted $($fake.DisplayName)"
        }
    }
}
