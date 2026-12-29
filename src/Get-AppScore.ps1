function Get-AppScore {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Finding
    )

    $points = @{ Permissions = 3; Owners = 2; Credentials = 1 }
    $fixes = @{
        Permissions = 'Confirm the app needs this access, and remove it if not'
        Owners      = 'Assign an active owner'
        Credentials = 'Remove or replace the secret or certificate'
    }

    $results = foreach ($group in $Finding | Group-Object AppId) {
        $worstFirst = $group.Group | Sort-Object { $points[$_.Check] } -Descending
        $checks = @($worstFirst.Check | Select-Object -Unique)

        $score = 0
        foreach ($check in $checks) {
            $score += $points[$check]
        }

        [pscustomobject]@{
            AppName      = $group.Group[0].AppName
            AppId        = $group.Name
            Score        = $score
            ChecksFailed = $checks.Count
            Reasons      = @($worstFirst.Reason)
            Fixes        = @($checks | ForEach-Object { $fixes[$_] })
        }
    }

    $results | Sort-Object @{ e = 'Score'; Descending = $true }, @{ e = 'ChecksFailed'; Descending = $true }, AppName
}
