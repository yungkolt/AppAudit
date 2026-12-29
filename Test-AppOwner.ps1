function Test-AppOwner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)] $App
    )

    process {
        $active = @($App.Owners | Where-Object { $_ -and $_.Enabled -ne $false })

        if ($App.Owners.Count -eq 0) {
            $reason = 'No owner'
        }
        elseif ($active.Count -eq 0) {
            $reason = 'Only disabled owners'
        }
        else {
            return
        }

        [pscustomobject]@{
            AppName = $App.DisplayName
            AppId   = $App.AppId
            Check   = 'Owners'
            Reason  = $reason
        }
    }
}
