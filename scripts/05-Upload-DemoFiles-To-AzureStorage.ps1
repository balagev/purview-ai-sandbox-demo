<#
Uploads the generated synthetic demo files to the Azure Storage Account created by Bicep.
Requires Azure CLI login and RBAC rights to upload blobs.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$StorageAccountName,

    [string]$SourcePath = "../sample-data/generated"
)

$ErrorActionPreference = "Stop"
$sourceRoot = Resolve-Path -Path (Join-Path $PSScriptRoot $SourcePath)

$map = @{
    "HR" = "sandbox-docs"
    "Finance" = "sandbox-docs"
    "Strategy" = "sandbox-docs"
    "RAG-Datasets" = "rag-datasets"
    "FineTune" = "fine-tune"
    "Config" = "sandbox-docs"
    "Logs" = "security-logs"
}

foreach ($entry in $map.GetEnumerator()) {
    $folder = Join-Path $sourceRoot $entry.Key
    if (Test-Path $folder) {
        Write-Host "Uploading $folder to container $($entry.Value)"
        az storage blob upload-batch `
          --account-name $StorageAccountName `
          --auth-mode login `
          --destination $entry.Value `
          --source $folder `
          --overwrite true | Out-Null
    }
}

Write-Host "Storage upload complete."
