<#
Checks the local tooling needed for the demo scripts.
Run from PowerShell 7+ where possible.
#>
$ErrorActionPreference = "Stop"

Write-Host "Checking Azure CLI..."
az version | Out-Null

Write-Host "Checking PowerShell modules..."
$modules = @(
    "PnP.PowerShell",
    "ExchangeOnlineManagement",
    "Microsoft.Online.SharePoint.PowerShell"
)

foreach ($module in $modules) {
    if (-not (Get-Module -ListAvailable -Name $module)) {
        Write-Warning "Module missing: $module"
        Write-Host "Install with: Install-Module $module -Scope CurrentUser"
    } else {
        Write-Host "Found: $module"
    }
}

Write-Host "Done."
