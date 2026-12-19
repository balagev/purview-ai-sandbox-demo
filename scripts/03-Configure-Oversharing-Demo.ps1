<#
Intentionally adds a broad demo group/user to the AI Playground Members group.
Use only in a test tenant. Do not run in production.

Because tenant naming for built-in broad claims can differ, this script expects an explicit group or user login name.
Example BroadPrincipalLoginName:
  ai-demo-all-users@contoso.com
  c:0t.c|tenant|<group-object-id>
#>
param(
    # Client ID of your own Entra app registration for PnP PowerShell (see README: SharePoint prerequisites).
    [string]$ClientId = $env:ENTRAID_APP_ID,

    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    [Parameter(Mandatory=$true)]
    [string]$BroadPrincipalLoginName,

    [switch]$IUnderstandThisCreatesIntentionalOversharing
)

$ErrorActionPreference = "Stop"

if (-not $IUnderstandThisCreatesIntentionalOversharing) {
    throw "This script intentionally creates oversharing. Re-run with -IUnderstandThisCreatesIntentionalOversharing in a demo tenant only."
}

Import-Module PnP.PowerShell -ErrorAction Stop
if (-not $ClientId) { throw "Pass -ClientId or set ENTRAID_APP_ID. PnP PowerShell needs your own Entra app registration (Register-PnPEntraIDAppForInteractiveLogin)." }
Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId

$web = Get-PnPWeb -Includes AssociatedMemberGroup
$membersGroup = $web.AssociatedMemberGroup

Write-Host "Adding $BroadPrincipalLoginName to $($membersGroup.Title)"
Add-PnPGroupMember -LoginName $BroadPrincipalLoginName -Group $membersGroup.Title

Write-Host "Intentional oversharing configured for demo purposes."
