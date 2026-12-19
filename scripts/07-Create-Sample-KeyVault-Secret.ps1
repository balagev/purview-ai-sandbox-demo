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
if ($LASTEXITCODE -ne 0) {
    throw "Could not create the secret. You need Key Vault Secrets Officer on $KeyVaultName (deploy-azure.ps1 assigns it to the signed-in user; role assignments can take a few minutes to apply)."
}
Write-Host "Fake demo secret created in Key Vault: demo-openai-key-fake"
