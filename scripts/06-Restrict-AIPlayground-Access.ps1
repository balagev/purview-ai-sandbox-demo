<#
Remediation script for the AI Sandbox Breach demo.
It disables external sharing at site level, removes specified broad principals from the Members group,
and adds an approved group or user.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$TenantName,

    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    [Parameter(Mandatory=$true)]
    [string]$ApprovedPrincipalLoginName,

    [string[]]$BroadPrincipalsToRemove = @(),

    [switch]$WhatIfMode
)

$ErrorActionPreference = "Stop"
Import-Module PnP.PowerShell -ErrorAction Stop

$AdminUrl = "https://$TenantName-admin.sharepoint.com"

Write-Host "Connecting to admin site: $AdminUrl"
Connect-PnPOnline -Url $AdminUrl -Interactive

if ($WhatIfMode) {
    Write-Host "WHATIF: Would disable external sharing for $SiteUrl"
} else {
    Set-PnPTenantSite -Url $SiteUrl -SharingCapability Disabled
}

Write-Host "Connecting to target site: $SiteUrl"
Connect-PnPOnline -Url $SiteUrl -Interactive
$web = Get-PnPWeb -Includes AssociatedMemberGroup
$membersGroup = $web.AssociatedMemberGroup.Title

foreach ($principal in $BroadPrincipalsToRemove) {
    if ($WhatIfMode) {
        Write-Host "WHATIF: Would remove $principal from $membersGroup"
    } else {
        try {
            Remove-PnPGroupMember -LoginName $principal -Group $membersGroup -ErrorAction Stop
            Write-Host "Removed $principal from $membersGroup"
        } catch {
            Write-Warning "Could not remove $principal from $membersGroup: $($_.Exception.Message)"
        }
    }
}

if ($WhatIfMode) {
    Write-Host "WHATIF: Would add $ApprovedPrincipalLoginName to $membersGroup"
} else {
    Add-PnPGroupMember -LoginName $ApprovedPrincipalLoginName -Group $membersGroup
    Write-Host "Added $ApprovedPrincipalLoginName to $membersGroup"
}

Write-Host "Remediation completed."
