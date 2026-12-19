# File inventory

## Deployment

- `deploy/main.bicep`: Entry point for Azure deployment.
- `deploy/modules/storage.bicep`: Storage Account, containers and optional Storage Blob Data Contributor role assignment.
- `deploy/modules/keyvault.bicep`: Key Vault with RBAC authorization and optional Key Vault Secrets Officer role assignment.
- `deploy/modules/loganalytics.bicep`: Log Analytics workspace.
- `deploy/modules/network-private-endpoints.bicep`: Optional private endpoint scaffold.
- `deploy/main.parameters.json`: ARM parameter file.
- `deploy/main.bicepparam`: Bicep parameter file.
- `deploy/deploy-azure.ps1`: PowerShell deployment helper.
- `deploy/deploy-azure.sh`: Bash deployment helper.

## Scripts

- `00-Prerequisites.ps1`: Local module/tooling checks.
- `01-Create-DemoFiles.ps1`: Creates synthetic demo files.
- `02-Create-AIPlayground-SharePoint.ps1`: Creates SharePoint site and folders.
- `03-Configure-Oversharing-Demo.ps1`: Intentionally configures broad demo access.
- `04-Upload-DemoFiles-To-SharePoint.ps1`: Uploads sample data to SharePoint.
- `05-Upload-DemoFiles-To-AzureStorage.ps1`: Uploads sample data to Azure Storage.
- `06-Restrict-AIPlayground-Access.ps1`: Remediation script.
- `07-Create-Sample-KeyVault-Secret.ps1`: Creates fake secret in Key Vault.
- `08-Connect-CompliancePowerShell.ps1`: Connects to Security & Compliance PowerShell.
- `09-Reset-Demo.ps1`: Restores sharing and oversharing so the demo can be run again.

## Policies

- `dlp-ai-policy-design.json`: Conceptual DLP design artifact.
- `purview-dlp-ai-edge-policy-template.ps1`: Guarded PowerShell template.
- `sensitivity-labels-demo-taxonomy.md`: Demo label taxonomy.
- `purview-configuration-checklist.md`: Purview setup checklist.

## KQL

- `01-ai-app-activity-overview.kql`
- `02-dlp-ai-events-timeline.kql`
- `03-sharepoint-ai-playground-activity.kql`
- `04-exposed-secret-file-access.kql`
- `05-user-ai-risk-summary.kql`
- `06-synthetic-demo-events-loganalytics.kql`
- `07-sharepoint-ai-playground-activity-defender.kql`: AI Playground SharePoint activity in Defender Advanced Hunting (no Sentinel needed)

## Copilot prompts

- `security-copilot-prompts.md`
