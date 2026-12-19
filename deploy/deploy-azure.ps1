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
    [string]$ParametersFile = "./main.parameters.json"
)

$ErrorActionPreference = "Stop"

az account set --subscription $SubscriptionId
az group create --name $ResourceGroupName --location $Location | Out-Null

az deployment group create `
  --resource-group $ResourceGroupName `
  --template-file "./main.bicep" `
  --parameters "@$ParametersFile"
