BeforeAll {
    . "$PSScriptRoot/../src/Export-AuditReport.ps1"
}

Describe 'Export-AuditReport' {
    It 'writes both files with the app, its reasons and its fixes' {
        $score = [pscustomobject]@{ AppName = 'Example'; AppId = 'app-1'; Score = 2; ChecksFailed = 1; Reasons = @('No owner'); Fixes = @('Assign an active owner') }

        Export-AuditReport -Score $score -AppCount 5 -Folder "$TestDrive/one"

        $row = Import-Csv "$TestDrive/one/report.csv"
        $row.AppName | Should -Be 'Example'
        $row.Reasons | Should -Be 'No owner'
        Get-Content "$TestDrive/one/report.html" -Raw | Should -Match 'Assign an active owner'
    }

    It 'shows an app name as text, never as HTML' {
        $score = [pscustomobject]@{ AppName = '<script>alert(1)</script>'; AppId = 'app-1'; Score = 2; ChecksFailed = 1; Reasons = @('No owner'); Fixes = @('Assign an active owner') }

        Export-AuditReport -Score $score -AppCount 5 -Folder "$TestDrive/two"

        Get-Content "$TestDrive/two/report.html" -Raw | Should -Not -Match '<script>'
    }

    It 'still writes a report when nothing is wrong' {
        Export-AuditReport -Score @() -AppCount 5 -Folder "$TestDrive/three"

        Get-Content "$TestDrive/three/report.html" -Raw | Should -Match 'No problems found'
    }
}

