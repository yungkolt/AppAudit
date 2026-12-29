BeforeAll {
    . "$PSScriptRoot/../src/Get-AppScore.ps1"

    function New-Finding($AppName, $Check, $Reason = 'Example reason') {
        [pscustomobject]@{ AppName = $AppName; AppId = "id-$AppName"; Check = $Check; Reason = $Reason }
    }
}

Describe 'Get-AppScore' {
    It 'adds up the points for each failed check' {
        $findings = (New-Finding 'Worst' 'Credentials'), (New-Finding 'Worst' 'Owners'), (New-Finding 'Worst' 'Permissions')

        $result = Get-AppScore -Finding $findings

        $result.Score | Should -Be 6
        $result.ChecksFailed | Should -Be 3
        $result.Fixes[0] | Should -BeLike 'Confirm the app needs this access*'
    }

    It 'counts a check once, but keeps every reason' {
        $findings = (New-Finding 'App' 'Permissions' 'Mail.Read'), (New-Finding 'App' 'Permissions' 'Mail.Send')

        $result = Get-AppScore -Finding $findings

        $result.Score | Should -Be 3
        $result.Reasons.Count | Should -Be 2
    }

    It 'puts the worst app first' {
        $findings = (New-Finding 'Minor' 'Credentials'), (New-Finding 'Major' 'Permissions'), (New-Finding 'Middle' 'Owners')

        (Get-AppScore -Finding $findings).AppName | Should -Be 'Major', 'Middle', 'Minor'
    }

    It 'returns nothing when there are no findings' {
        Get-AppScore -Finding @() | Should -BeNullOrEmpty
    }
}

