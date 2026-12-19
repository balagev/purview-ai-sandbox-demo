<#
Checks the local tooling needed for the demo scripts.
Run from PowerShell 7.4 or later (required by PnP.PowerShell 3.x).
#>
$ErrorActionPreference = "Stop"

Write-Host "Checking PowerShell version..."
if ($PSVersionTable.PSVersion -lt [version]"7.4") {
    Write-Warning "PowerShell $($PSVersionTable.PSVersion) found. PnP.PowerShell 3.x needs PowerShell 7.4 or later."
} else {
    Write-Host "Found: PowerShell $($PSVersionTable.PSVersion)"
}

Write-Host "Checking Azure CLI..."
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Warning "Azure CLI missing. Install from https://aka.ms/installazurecli"
} else {
    Write-Host "Found: Azure CLI"
}

Write-Host "Checking PowerShell modules..."
$modules = @(
    "PnP.PowerShell",
    "ExchangeOnlineManagement"
)

foreach ($module in $modules) {
    if (-not (Get-Module -ListAvailable -Name $module)) {
        Write-Warning "Module missing: $module"
        Write-Host "Install with: Install-Module $module -Scope CurrentUser"
    } else {
        Write-Host "Found: $module"
    }
}

Write-Host "Checking PnP client ID..."
if (-not $env:ENTRAID_APP_ID) {
    Write-Warning "ENTRAID_APP_ID is not set. Scripts 02, 03, 04 and 06 need your own Entra app registration for PnP PowerShell."
    Write-Host "Create one with: Register-PnPEntraIDAppForInteractiveLogin -ApplicationName 'PnP AI Sandbox Demo' -Tenant <tenant>.onmicrosoft.com"
    Write-Host "Then pass -ClientId <app-id> to the scripts or set: `$env:ENTRAID_APP_ID = '<app-id>'"
} else {
    Write-Host "Found: ENTRAID_APP_ID"
}

Write-Host "Done."
