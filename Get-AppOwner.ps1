function Get-AppOwner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $ApplicationId
    )

    $owners = Get-MgApplicationOwner -ApplicationId $ApplicationId -All -Property 'id', 'displayName', 'accountEnabled' -ErrorAction Stop

    foreach ($owner in $owners) {
        [pscustomobject]@{
            Id      = $owner.Id
            Name    = $owner.AdditionalProperties['displayName']
            Enabled = $owner.AdditionalProperties['accountEnabled']
        }
    }
}

