<#
Remediation script for the AI Sandbox Breach demo.
It disables external sharing at site level, removes specified broad principals from the Members group,
and adds an approved group or user.
#>
param(
    # Client ID of your own Entra app registration for PnP PowerShell (see README: SharePoint prerequisites).
    [string]$ClientId = $env:ENTRAID_APP_ID,

    [Parameter(Mandatory=$true)]
    [string]$TenantName,

    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    [Parameter(Mandatory=$true)]
    [string]$ApprovedPrincipalLoginName,

    [string[]]$BroadPrincipalsToRemove = @(),

    # Also remove the built-in "Everyone except external users" claim (added by 03 -UseEveryoneExceptExternalUsers).
    [switch]$RemoveEveryoneExceptExternalUsers,

    [switch]$WhatIfMode
)

$ErrorActionPreference = "Stop"
Import-Module PnP.PowerShell -ErrorAction Stop
if (-not $ClientId) { throw "Pass -ClientId or set ENTRAID_APP_ID. PnP PowerShell needs your own Entra app registration (Register-PnPEntraIDAppForInteractiveLogin)." }

$AdminUrl = "https://$TenantName-admin.sharepoint.com"

Write-Host "Connecting to admin site: $AdminUrl"
Connect-PnPOnline -Url $AdminUrl -Interactive -ClientId $ClientId

if ($WhatIfMode) {
    Write-Host "WHATIF: Would disable external sharing for $SiteUrl"
} else {
    Set-PnPTenantSite -Url $SiteUrl -SharingCapability Disabled
}

Write-Host "Connecting to target site: $SiteUrl"
Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId
$web = Get-PnPWeb -Includes AssociatedMemberGroup
$membersGroup = $web.AssociatedMemberGroup.Title

if ($RemoveEveryoneExceptExternalUsers) {
    $BroadPrincipalsToRemove += "c:0-.f|rolemanager|spo-grid-all-users/$(Get-PnPTenantId)"
}

foreach ($principal in $BroadPrincipalsToRemove) {
    if ($WhatIfMode) {
        Write-Host "WHATIF: Would remove $principal from $membersGroup"
    } else {
        try {
            Remove-PnPGroupMember -LoginName $principal -Group $membersGroup -ErrorAction Stop
            Write-Host "Removed $principal from $membersGroup"
        } catch {
            Write-Warning "Could not remove $principal from ${membersGroup}: $($_.Exception.Message)"
        }
    }
}

if ($WhatIfMode) {
    Write-Host "WHATIF: Would add $ApprovedPrincipalLoginName to $membersGroup"
} else {
    Add-PnPGroupMember -LoginName $ApprovedPrincipalLoginName -Group $membersGroup
    Write-Host "Added $ApprovedPrincipalLoginName to $membersGroup"
}

if ($WhatIfMode) {
    Write-Host "WhatIf run completed. No changes were made."
}
else {
    Write-Host "Remediation completed."
}
