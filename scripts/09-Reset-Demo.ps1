<#
Resets the AI Playground to its "breached" starting state so the demo can be run again after remediation (06).
It re-enables sharing at site level, removes the approved principal added by 06, and adds the broad principal back.
Use only in a test tenant.
#>
param(
    # Client ID of your own Entra app registration for PnP PowerShell (see README: SharePoint prerequisites).
    [string]$ClientId = $env:ENTRAID_APP_ID,

    [Parameter(Mandatory=$true)]
    [string]$TenantName,

    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    # The principal that 06 added (for example ai-developers). Removed again so the demo starts clean.
    [string]$ApprovedPrincipalLoginName,

    # Broad principal to add back. Default: the built-in "Everyone except external users" claim.
    [string]$BroadPrincipalLoginName,

    # Site sharing level to restore. The tenant-level setting still caps it.
    [ValidateSet("Disabled", "ExistingExternalUserSharingOnly", "ExternalUserSharingOnly", "ExternalUserAndGuestSharing")]
    [string]$SharingCapability = "ExternalUserSharingOnly",

    [switch]$IUnderstandThisCreatesIntentionalOversharing
)

$ErrorActionPreference = "Stop"

if (-not $IUnderstandThisCreatesIntentionalOversharing) {
    throw "This script recreates intentional oversharing. Re-run with -IUnderstandThisCreatesIntentionalOversharing in a demo tenant only."
}

Import-Module PnP.PowerShell -ErrorAction Stop
if (-not $ClientId) { throw "Pass -ClientId or set ENTRAID_APP_ID. PnP PowerShell needs your own Entra app registration (Register-PnPEntraIDAppForInteractiveLogin)." }

$AdminUrl = "https://$TenantName-admin.sharepoint.com"
Write-Host "Connecting to admin site: $AdminUrl"
Connect-PnPOnline -Url $AdminUrl -Interactive -ClientId $ClientId
Set-PnPTenantSite -Url $SiteUrl -SharingCapability $SharingCapability
Write-Host "Site sharing set to $SharingCapability"

Write-Host "Connecting to site: $SiteUrl"
Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId
$membersGroup = (Get-PnPWeb -Includes AssociatedMemberGroup).AssociatedMemberGroup.Title

if ($ApprovedPrincipalLoginName) {
    try {
        Remove-PnPGroupMember -LoginName $ApprovedPrincipalLoginName -Group $membersGroup -ErrorAction Stop
        Write-Host "Removed $ApprovedPrincipalLoginName from $membersGroup"
    } catch {
        Write-Warning "Could not remove $ApprovedPrincipalLoginName from ${membersGroup}: $($_.Exception.Message)"
    }
}

if (-not $BroadPrincipalLoginName) {
    $BroadPrincipalLoginName = "c:0-.f|rolemanager|spo-grid-all-users/$(Get-PnPTenantId)"
}
Add-PnPGroupMember -LoginName $BroadPrincipalLoginName -Group $membersGroup
Write-Host "Added $BroadPrincipalLoginName to $membersGroup"

Write-Host "Members of ${membersGroup}:"
Get-PnPGroupMember -Group $membersGroup | Select-Object Title, LoginName | Format-Table -AutoSize

Write-Host "Demo reset completed."
