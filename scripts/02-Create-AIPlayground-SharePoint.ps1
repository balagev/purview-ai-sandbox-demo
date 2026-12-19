<#
Creates the SharePoint AI Playground site and base folders.
Requires PnP.PowerShell and suitable SharePoint admin permissions.
#>
param(
    # Client ID of your own Entra app registration for PnP PowerShell (see README: SharePoint prerequisites).
    [string]$ClientId = $env:ENTRAID_APP_ID,

    [Parameter(Mandatory=$true)]
    [string]$TenantName,

    [Parameter(Mandatory=$true)]
    [string]$OwnerUpn,

    [string]$SiteName = "AI Playground Demo",
    [string]$SiteUrl = "https://$TenantName.sharepoint.com/sites/AI-Playground-Demo",
    [int]$TimeZone = 4
)

$ErrorActionPreference = "Stop"
$AdminUrl = "https://$TenantName-admin.sharepoint.com"

Import-Module PnP.PowerShell -ErrorAction Stop
if (-not $ClientId) { throw "Pass -ClientId or set ENTRAID_APP_ID. PnP PowerShell needs your own Entra app registration (Register-PnPEntraIDAppForInteractiveLogin)." }

Write-Host "Connecting to SharePoint admin: $AdminUrl"
Connect-PnPOnline -Url $AdminUrl -Interactive -ClientId $ClientId

$existing = Get-PnPTenantSite -Url $SiteUrl -ErrorAction SilentlyContinue
if (-not $existing) {
    Write-Host "Creating site: $SiteUrl"
    New-PnPTenantSite -Title $SiteName -Url $SiteUrl -Owner $OwnerUpn -Template "STS#3" -TimeZone $TimeZone -StorageQuota 1024 -Wait
} else {
    Write-Host "Site already exists: $SiteUrl"
}

Write-Host "Connecting to site: $SiteUrl"
Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId

$folders = @("RAG-Datasets", "FineTune", "Config", "Logs", "HR", "Finance", "Strategy")
foreach ($folder in $folders) {
    try {
        Add-PnPFolder -Name $folder -Folder "Shared Documents" -ErrorAction Stop | Out-Null
        Write-Host "Created folder: $folder"
    } catch {
        Write-Host "Folder already exists or could not be created: $folder"
    }
}

Write-Host "AI Playground SharePoint site prepared: $SiteUrl"
