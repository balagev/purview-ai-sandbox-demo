<#
Intentionally adds a broad principal to the AI Playground Members group.
Use only in a test tenant. Do not run in production.

Recommended: -UseEveryoneExceptExternalUsers adds the built-in "Everyone except external users" claim,
which is what oversharing reports usually flag. Alternatively pass an explicit group or user login name:
  ai-demo-all-users@contoso.com
  c:0t.c|tenant|<group-object-id>
#>
param(
    # Client ID of your own Entra app registration for PnP PowerShell (see README: SharePoint prerequisites).
    [string]$ClientId = $env:ENTRAID_APP_ID,

    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    [string]$BroadPrincipalLoginName,

    [switch]$UseEveryoneExceptExternalUsers,

    [switch]$IUnderstandThisCreatesIntentionalOversharing
)

$ErrorActionPreference = "Stop"

if (-not $IUnderstandThisCreatesIntentionalOversharing) {
    throw "This script intentionally creates oversharing. Re-run with -IUnderstandThisCreatesIntentionalOversharing in a demo tenant only."
}
if (-not $UseEveryoneExceptExternalUsers -and -not $BroadPrincipalLoginName) {
    throw "Pass -UseEveryoneExceptExternalUsers or -BroadPrincipalLoginName."
}

Import-Module PnP.PowerShell -ErrorAction Stop
if (-not $ClientId) { throw "Pass -ClientId or set ENTRAID_APP_ID. PnP PowerShell needs your own Entra app registration (Register-PnPEntraIDAppForInteractiveLogin)." }
Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId

if ($UseEveryoneExceptExternalUsers) {
    $tenantId = Get-PnPTenantId
    $BroadPrincipalLoginName = "c:0-.f|rolemanager|spo-grid-all-users/$tenantId"
}

$web = Get-PnPWeb -Includes AssociatedMemberGroup
$membersGroup = $web.AssociatedMemberGroup

Write-Host "Adding $BroadPrincipalLoginName to $($membersGroup.Title)"
Add-PnPGroupMember -LoginName $BroadPrincipalLoginName -Group $membersGroup.Title

Write-Host "Intentional oversharing configured for demo purposes."
