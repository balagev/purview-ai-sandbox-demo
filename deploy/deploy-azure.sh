#!/usr/bin/env bash
set -euo pipefail

SUBSCRIPTION_ID="${1:?Usage: ./deploy-azure.sh <subscription-id> [resource-group] [location]}"
RESOURCE_GROUP="${2:-rg-purview-ai-sandbox-demo}"
LOCATION="${3:-westeurope}"

az account set --subscription "$SUBSCRIPTION_ID"
az group create --name "$RESOURCE_GROUP" --location "$LOCATION" >/dev/null
az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --template-file ./main.bicep \
  --parameters @./main.parameters.json
