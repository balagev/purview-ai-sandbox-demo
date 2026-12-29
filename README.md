# Purview AI Sandbox Demo Environment

This repository contains a deployment and demo kit for the **AI Sandbox Breach** scenario used in the article series
**AI-Ready Data Security: Purview meets Security Copilot** on [balagev.eu](https://balagev.eu).

> [!WARNING]
> **Demo use only.** Run this kit only in a dedicated test tenant and a test Azure subscription.
> Some scripts intentionally create risky configurations (for example oversharing a SharePoint site) to make the scenario visible.
> All files, names and "secrets" in this repository are synthetic. Never add real personal, customer, financial or production data,
> and never commit real credentials. See [Disclaimer](#disclaimer).

The kit intentionally separates what can be deployed with Azure Bicep from what must be configured in Microsoft 365 / Microsoft Purview.

## What this kit deploys with Bicep

The Bicep deployment creates the Azure-side demo foundation:

- Azure Storage Account with containers:
  - `sandbox-docs`
  - `rag-datasets`
  - `fine-tune`
  - `security-logs`
- Azure Key Vault with RBAC authorization enabled.
- Log Analytics workspace.
- Optional VNet + Private Endpoint scaffold for Storage Blob and Key Vault.

## What cannot be fully deployed with Bicep

Microsoft Purview compliance configuration is not an ARM/Bicep deployment model. The following items are provided as scripts, templates, prompts, and checklists:

- SharePoint AI Playground creation and file upload.
- Intentional oversharing setup for demo purposes.
- Sensitivity label and DLP policy design.
- Security & Compliance PowerShell connection helper.
- KQL hunting / investigation queries.
- Security Copilot prompts.
- Remediation script to restrict access.

## Package structure

```text
purview-ai-sandbox-demo/
  deploy/
    main.bicep
    main.parameters.json
    main.bicepparam
    deploy-azure.ps1
    deploy-azure.sh
    modules/
  scripts/
    00-Prerequisites.ps1
    01-Create-DemoFiles.ps1
    02-Create-AIPlayground-SharePoint.ps1
    03-Configure-Oversharing-Demo.ps1
    04-Upload-DemoFiles-To-SharePoint.ps1
    05-Upload-DemoFiles-To-AzureStorage.ps1
    06-Restrict-AIPlayground-Access.ps1
    07-Create-Sample-KeyVault-Secret.ps1
    08-Connect-CompliancePowerShell.ps1
    09-Reset-Demo.ps1
  policies/
    dlp-ai-policy-design.json
    purview-dlp-ai-edge-policy-template.ps1
    sensitivity-labels-demo-taxonomy.md
    purview-configuration-checklist.md
  kql/
    01-ai-app-activity-overview.kql
    02-dlp-ai-events-timeline.kql
    03-sharepoint-ai-playground-activity.kql
    04-exposed-secret-file-access.kql
    05-user-ai-risk-summary.kql
    06-synthetic-demo-events-loganalytics.kql
    07-sharepoint-ai-playground-activity-defender.kql
  copilot-prompts/
    security-copilot-prompts.md
  sample-data/generated/
    synthetic demo files
```

## Step-by-step walkthrough with screenshots

Each article in the series has a click-by-click walkthrough with screenshots and PowerShell alternatives in
[`docs/walkthrough/`](docs/walkthrough/README.md). The planned screenshots are listed in
[`docs/walkthrough/SHOTLIST.md`](docs/walkthrough/SHOTLIST.md).

## Quick start

### 1. Deploy Azure resources

From the `deploy` folder:

```powershell
./deploy-azure.ps1 -SubscriptionId "<subscription-id>" -ResourceGroupName "rg-purview-ai-sandbox-demo" -Location "westeurope"
```

or with Bash:

```bash
./deploy-azure.sh <subscription-id> rg-purview-ai-sandbox-demo westeurope
```

The deployment scripts give the signed-in user **Storage Blob Data Contributor** on the storage account and
**Key Vault Secrets Officer** on the vault, so that steps 5 and the Key Vault demo work without extra setup.
Role assignments can take a few minutes to apply.

After deployment, note the output values:

- `storageAccountName`
- `keyVaultName`
- `logAnalyticsWorkspaceName`

### 2. Generate synthetic files

From the `scripts` folder:

```powershell
./01-Create-DemoFiles.ps1
```

The repository already contains generated synthetic sample files, but this script lets you recreate them.

### 3. Create the SharePoint AI Playground

The SharePoint scripts (02, 03, 04, 06) use PnP.PowerShell 3.x, which needs PowerShell 7.4+ and **your own Entra app registration**
(the shared "PnP Management Shell" app was retired in September 2024). Create it once per tenant (a Global Administrator
must consent), then pass its client ID with `-ClientId` or set it in the session:

```powershell
Install-Module PnP.PowerShell -Scope CurrentUser
Register-PnPEntraIDAppForInteractiveLogin -ApplicationName "PnP AI Sandbox Demo" -Tenant "contoso.onmicrosoft.com"
$env:ENTRAID_APP_ID = "<application-client-id>"
```

`./00-Prerequisites.ps1` checks all of this.

`-TenantName` is the SharePoint tenant name (`<TenantName>.sharepoint.com`), which comes from the tenant's initial
`*.onmicrosoft.com` domain. It can differ from your sign-in domain if you use a custom domain.

```powershell
./02-Create-AIPlayground-SharePoint.ps1 `
  -TenantName "contoso" `
  -OwnerUpn "admin@contoso.onmicrosoft.com"
```

### 4. Upload synthetic demo files to SharePoint

```powershell
./04-Upload-DemoFiles-To-SharePoint.ps1 `
  -SiteUrl "https://contoso.sharepoint.com/sites/AI-Playground-Demo"
```

### 5. Upload synthetic demo files to Azure Storage

```powershell
./05-Upload-DemoFiles-To-AzureStorage.ps1 `
  -StorageAccountName "<storageAccountName>"
```

### 6. Optional: create intentional oversharing

Use only in a demo tenant. The built-in *Everyone except external users* claim is what oversharing reports usually flag,
and it gives every internal test user (for example the user on your test device) access to the files.

```powershell
./03-Configure-Oversharing-Demo.ps1 `
  -SiteUrl "https://contoso.sharepoint.com/sites/AI-Playground-Demo" `
  -UseEveryoneExceptExternalUsers `
  -IUnderstandThisCreatesIntentionalOversharing
```

To use a specific group instead, pass `-BroadPrincipalLoginName "c:0t.c|tenant|<group-object-id>"`.

### 7. Configure Purview controls

Use the files in `policies/`:

- `purview-configuration-checklist.md`
- `sensitivity-labels-demo-taxonomy.md`
- `dlp-ai-policy-design.json`
- `purview-dlp-ai-edge-policy-template.ps1`

Recommended approach:

1. Create or confirm demo labels.
2. Publish labels to demo users.
3. Label one generated strategy or HR file as `Confidential`.
4. Create the DLP policy in the Purview portal: **Inline web traffic**, adaptive app scope **All unmanaged AI apps**,
   location **Edge for Business**, scoped to a pilot group. Start in simulation mode.
5. Move to block only after confirming scope. In block mode, included users can't open other browsers on managed devices.
6. Run the paste test from an Intune-managed Windows device in Edge for Business, with the content of
   `Finance/Supplier_Payment_Details.txt` (it matches *Credit Card Number* and *IBAN*).

> [!NOTE]
> Pasted text carries no sensitivity label, so the paste test is matched by sensitive information types; labels apply to file uploads.
> Browser DLP enforces only the [supported AI apps](https://learn.microsoft.com/purview/dlp-browser-dlp-learn#supported-cloud-apps)
> (for example ChatGPT, Gemini, DeepSeek). Claude is not on that list.
> Check detection before the demo: `Test-DataClassification -TextToClassify (Get-Content <file> -Raw)`.

### 8. Run investigation queries

Use the KQL files in `kql/`. Update tenant-specific values, especially the SharePoint site URL and target user UPNs.

- Without Microsoft Sentinel, use `07-sharepoint-ai-playground-activity-defender.kql` in Defender Advanced Hunting instead of `03`.
- The `Device*` tables used by `01`, `02`, `04` and `05` need Microsoft Defender for Endpoint.
- Activity can take up to 24 hours to appear. Generate it (open the files, run the paste test) the day before the demo.

### 9. Use Security Copilot prompts

Use `copilot-prompts/security-copilot-prompts.md` as the demo script.

### 10. Remediate the AI Playground

```powershell
./06-Restrict-AIPlayground-Access.ps1 `
  -TenantName "contoso" `
  -SiteUrl "https://contoso.sharepoint.com/sites/AI-Playground-Demo" `
  -ApprovedPrincipalLoginName "ai-developers@contoso.com" `
  -RemoveEveryoneExceptExternalUsers `
  -WhatIfMode
```

Remove `-WhatIfMode` after validating the changes. If you used a specific group in step 6, pass it with `-BroadPrincipalsToRemove`.

### 11. Reset for the next run

Remediation is one-way. To run the demo again, restore sharing and oversharing:

```powershell
./09-Reset-Demo.ps1 `
  -TenantName "contoso" `
  -SiteUrl "https://contoso.sharepoint.com/sites/AI-Playground-Demo" `
  -ApprovedPrincipalLoginName "ai-developers@contoso.com" `
  -IUnderstandThisCreatesIntentionalOversharing
```

## Demo safety rules

- Use a dedicated test tenant or isolated pilot scope.
- Use only synthetic files and fake secrets.
- Do not use production documents.
- Do not upload real HR, customer, financial, regulated, legal or confidential data.
- Do not store real API keys in SharePoint or sample files.
- Start DLP in audit/test mode.
- Scope policies to a pilot group first.

## Recommended demo storyline

1. Developers create an AI Playground to test RAG and prompt engineering.
2. Synthetic but sensitive-looking files are uploaded.
3. A fake API key appears in a configuration file.
4. The site is intentionally overshared.
5. Purview / data posture review discovers sensitive data, oversharing and secrets.
6. DLP / Edge control blocks or warns when sensitive content is pasted into an unmanaged AI app.
7. Security Copilot helps summarize and reconstruct the timeline.
8. Remediation restricts access and moves secrets to Key Vault.

## Related articles

| Part | Article | Demo assets |
|---|---|---|
| 1 | [The New Threat Model of the AI Era](https://balagev.eu/posts/the-new-threat-model-of-the-ai-era/) | – |
| 2 | The AI Sandbox Breach (coming soon) | `scripts/`, `sample-data/` |
| 3 | Finding the Problem (coming soon) | `policies/`, `kql/04-*` |
| 4 | From Signals to Storyline (coming soon) | `copilot-prompts/`, `kql/` |
| 5 | Responding to AI Data Risks (coming soon) | `policies/`, `scripts/06-*` |
| 6 | Building an AI-Ready Data Security Architecture (coming soon) | `docs/architecture-notes.md` |

## References

- Microsoft Purview Data Security Posture Management overview: https://learn.microsoft.com/en-us/purview/data-security-posture-management-learn-about
- Microsoft Purview protections for AI: https://learn.microsoft.com/en-us/purview/ai-microsoft-purview
- Edge for Business DLP: https://learn.microsoft.com/en-us/deployedge/microsoft-edge-security-dlp
- Block sharing to unmanaged AI apps with Edge for Business: https://learn.microsoft.com/en-us/purview/dlp-create-policy-block-to-ai-via-edge
- Security & Compliance PowerShell DLP policy cmdlet: https://learn.microsoft.com/en-us/powershell/module/exchange/new-dlpcompliancepolicy
- Security & Compliance PowerShell DLP rule cmdlet: https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/new-dlpcompliancerule
- Security Copilot agents in Microsoft Purview: https://learn.microsoft.com/en-us/purview/copilot-in-purview-agents-overview
- Browser Data Security (inline DLP in Microsoft Edge for Business): https://learn.microsoft.com/en-us/purview/dlp-browser-dlp-learn
- Network Data Security: https://learn.microsoft.com/en-us/purview/dlp-network-data-security-learn
- All credentials sensitive information type: https://learn.microsoft.com/en-us/purview/sit-defn-all-creds

## Disclaimer

This kit is provided "as is" for learning and demonstration, without warranty of any kind (see [LICENSE](LICENSE)).
You are responsible for what you run in your tenant and subscription, including any Azure costs.

- Product capabilities, names, portal paths, cmdlet syntax and licensing change often and can vary by tenant,
  license and preview status. Validate every step against current Microsoft documentation before running it.
- The fake API key and password in `sample-data/` are intentionally shaped like secrets so that Purview classification
  and DLP can detect them. They are not valid credentials. GitHub secret scanning may still raise alerts for them.
- I built and tested this kit in my own test tenants, with the help of AI (Claude) for scripts, documentation and review.
- This is a personal project. It is not affiliated with or endorsed by Microsoft or my employer.
  Microsoft, Microsoft Purview, Security Copilot, Azure and SharePoint are trademarks of the Microsoft group of companies.

## License

MIT, see [LICENSE](LICENSE).
