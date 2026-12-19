<#
.SYNOPSIS
Deploys the Azure side of the Purview AI Sandbox demo.

.NOTES
This deploys only Azure resources: Storage Account, Key Vault, Log Analytics, and optional Private Endpoint scaffold.
Microsoft 365 / Purview / SharePoint configuration is handled separately by scripts and portal steps.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId,

    [string]$ResourceGroupName = "rg-purview-ai-sandbox-demo",
    [string]$Location = "westeurope",
    [string]$ParametersFile = (Join-Path $PSScriptRoot "main.parameters.json")
)

$ErrorActionPreference = "Stop"

function Assert-LastExitCode([string]$Step) {
    if ($LASTEXITCODE -ne 0) { throw "$Step failed (exit code $LASTEXITCODE)." }
}

az account set --subscription $SubscriptionId
Assert-LastExitCode "az account set"

az group create --name $ResourceGroupName --location $Location | Out-Null
Assert-LastExitCode "az group create"

# The signed-in user gets data-plane roles so that scripts 05 and 07 work without extra setup.
$deployerPrincipalId = az ad signed-in-user show --query id --output tsv
Assert-LastExitCode "az ad signed-in-user show"

az deployment group create `
  --resource-group $ResourceGroupName `
  --template-file (Join-Path $PSScriptRoot "main.bicep") `
  --parameters "@$ParametersFile" `
  --parameters location=$Location deployerPrincipalId=$deployerPrincipalId `
  --query "properties.outputs" `
  --output json
Assert-LastExitCode "az deployment group create"
