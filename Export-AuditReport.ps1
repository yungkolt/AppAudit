function Export-AuditReport {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Score,
        [Parameter(Mandatory)] [int] $AppCount,
        [Parameter(Mandatory)] [string] $Folder
    )

    New-Item -ItemType Directory -Path $Folder -Force | Out-Null

    $Score |
        Select-Object AppName, AppId, Score, ChecksFailed, @{ n = 'Reasons'; e = { $_.Reasons -join '; ' } }, @{ n = 'Fixes'; e = { $_.Fixes -join '; ' } } |
        Export-Csv -Path (Join-Path $Folder 'report.csv')

    $rows = foreach ($app in $Score) {
        $name = [System.Net.WebUtility]::HtmlEncode($app.AppName)
        $reasons = ($app.Reasons | ForEach-Object { "<li>$([System.Net.WebUtility]::HtmlEncode($_))</li>" }) -join ''
        $fixes = ($app.Fixes | ForEach-Object { "<li>$([System.Net.WebUtility]::HtmlEncode($_))</li>" }) -join ''
        "<tr><td class='score s$($app.Score)'>$($app.Score)</td><td class='name'>$name</td><td><ul>$reasons</ul></td><td><ul>$fixes</ul></td></tr>"
    }

    if (-not $rows) {
        $rows = "<tr><td colspan='4'>No problems found by these checks.</td></tr>"
    }

    $combined = @($Score | Where-Object { $_.ChecksFailed -gt 1 }).Count

    $html = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Entra App Access Audit</title>
<style>
body { font-family: system-ui, sans-serif; color: #1c2430; background: #f5f6f8; margin: 0; padding: 32px 20px; line-height: 1.45; }
main { max-width: 1040px; margin: auto; }
h1 { font-size: 26px; margin: 0; }
.date { color: #5b6675; margin: 4px 0 24px; }
.totals { display: flex; flex-wrap: wrap; gap: 32px; margin-bottom: 24px; }
.totals strong { display: block; font-size: 28px; }
.table { overflow-x: auto; background: #fff; border: 1px solid #dde1e7; border-radius: 8px; }
table { border-collapse: collapse; width: 100%; min-width: 720px; }
th, td { text-align: left; vertical-align: top; padding: 12px 16px; border-bottom: 1px solid #e8ebef; }
tr:last-child td { border-bottom: 0; }
th { font-size: 13px; color: #5b6675; }
ul { margin: 0; padding-left: 18px; }
.name { font-weight: 600; }
.score { font-size: 20px; font-weight: 700; color: #1c2430; border-left: 6px solid #e3b341; }
.s3, .s4 { border-left-color: #d9730d; }
.s5, .s6 { border-left-color: #c4314b; }
.note { color: #5b6675; font-size: 14px; }
</style>
</head>
<body>
<main>
<h1>Entra App Access Audit</h1>
<p class="date">$((Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm')) UTC</p>
<div class="totals">
<div><strong>$AppCount</strong>app registrations checked</div>
<div><strong>$($Score.Count)</strong>with at least one problem</div>
<div><strong>$combined</strong>failed more than one check</div>
</div>
<div class="table">
<table>
<thead><tr><th>Score</th><th>App</th><th>What is wrong</th><th>What to do</th></tr></thead>
<tbody>
$($rows -join "`n")
</tbody>
</table>
</div>
<p class="note">Each failed check adds points once: 3 for a high-risk permission, 2 for no active owner, 1 for an expired or expiring credential.</p>
</main>
</body>
</html>
"@

    $html | Set-Content -Path (Join-Path $Folder 'report.html')
}

