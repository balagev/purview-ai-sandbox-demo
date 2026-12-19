#!/usr/bin/env bash
set -euo pipefail

SUBSCRIPTION_ID="${1:?Usage: ./deploy-azure.sh <subscription-id> [resource-group] [location]}"
RESOURCE_GROUP="${2:-rg-purview-ai-sandbox-demo}"
LOCATION="${3:-westeurope}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

az account set --subscription "$SUBSCRIPTION_ID"
az group create --name "$RESOURCE_GROUP" --location "$LOCATION" >/dev/null

# The signed-in user gets data-plane roles so that scripts 05 and 07 work without extra setup.
DEPLOYER_PRINCIPAL_ID="$(az ad signed-in-user show --query id --output tsv)"

az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$SCRIPT_DIR/main.bicep" \
  --parameters "@$SCRIPT_DIR/main.parameters.json" \
  --parameters location="$LOCATION" deployerPrincipalId="$DEPLOYER_PRINCIPAL_ID" \
  --query "properties.outputs" \
  --output json
