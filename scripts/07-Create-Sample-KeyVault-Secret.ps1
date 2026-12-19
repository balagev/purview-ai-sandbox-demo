<#
Creates a fake demo secret in Key Vault to show the correct place for secrets.
This is intentionally not a real credential.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$KeyVaultName
)

$ErrorActionPreference = "Stop"
$fakeSecret = "sk-demo-000000000000000000000000000000000000000000000000"
az keyvault secret set --vault-name $KeyVaultName --name "demo-openai-key-fake" --value $fakeSecret | Out-Null
Write-Host "Fake demo secret created in Key Vault: demo-openai-key-fake"
