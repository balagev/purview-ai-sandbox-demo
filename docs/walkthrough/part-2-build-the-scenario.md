# Part 2 walkthrough: Build the scenario

Companion to *The AI Sandbox Breach* (Part 2, coming soon on [balagev.eu](https://balagev.eu)).
You build the AI Playground exactly as it appears in the story: an Azure foundation, a SharePoint site full of
synthetic sensitive files, a leaked fake API key, and intentional oversharing.

**Time needed:** about 60 minutes, plus up to 24 hours before activity shows up in Purview reports.

**You need:** a test Microsoft 365 tenant with Microsoft 365 E5 (or E5 Compliance), a test Azure subscription,
PowerShell 7.4+, Azure CLI, the PnP app registration from the [README](../../README.md#3-create-the-sharepoint-ai-playground),
and an Intune-managed Windows test device with Microsoft Edge for the paste test.

[← Walkthrough index](README.md) · [Part 3 walkthrough →](part-3-find-the-problem.md)

---

## Step 1: Deploy the Azure foundation

The Bicep template creates a storage account with four containers, a Key Vault with RBAC authorization, and a Log Analytics workspace.
It also gives your account the data roles that scripts 05 and 07 need.

From the repository folder:

```powershell
./deploy/deploy-azure.ps1 -SubscriptionId "<subscription-id>" -ResourceGroupName "rg-purview-ai-sandbox-demo" -Location "westeurope"
```

Any resource group name works; the walkthrough uses `rg-purview-ai-sandbox-demo`.

![Resource group with the demo resources](images/part-2/p2-01-azure-resource-group.png)
*Azure portal: the deployed demo resources.*

![Storage containers](images/part-2/p2-02-storage-containers.png)
*Azure portal: the four storage containers.*

Upload the synthetic files to the containers:

```powershell
./scripts/05-Upload-DemoFiles-To-AzureStorage.ps1 -StorageAccountName "<storageAccountName>"
```

## Step 2: Create the AI Playground site

**In the portal:** SharePoint admin center → **Sites** → **Active sites** → **Create** → **Team site** (or a communication site) →
name it *AI Playground Demo*, set yourself as owner, and finish.

<details>
<summary>PowerShell alternative</summary>

```powershell
$env:ENTRAID_APP_ID = "<client-id>"
./scripts/02-Create-AIPlayground-SharePoint.ps1 -TenantName "<tenant>" -OwnerUpn "admin@<tenant>.onmicrosoft.com"
```

The script creates the site and the folders HR, Finance, Strategy, RAG-Datasets, FineTune, Config and Logs.
</details>

## Step 3: Upload the synthetic files

**In the portal:** open the site → **Documents** → create the folders above → drag the matching folders from
`sample-data/generated/` into the library.

<details>
<summary>PowerShell alternative</summary>

```powershell
./scripts/04-Upload-DemoFiles-To-SharePoint.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/AI-Playground-Demo"
```
</details>

![AI Playground document library](images/part-2/p2-03-sharepoint-site-library.png)
*SharePoint: the AI Playground with the synthetic files.*

Open `Config/fake_api_key_config.json`. This is the "leaked secret" from the story. It is fake.
`Config/app-connection-strings.txt` holds the same fake connection string: SharePoint does not parse `.json` files, so
Purview finds the credential only in the `.txt` copy (see Part 3, step 3).

![Fake API key in the config file](images/part-2/p2-04-config-file-fake-key.png)
*SharePoint: the fake API key and connection string.*

## Step 4: Create the intentional oversharing

> [!WARNING]
> This step deliberately creates oversharing. Do it only in a test tenant.

The oversharing in the story is the classic one: *Everyone except external users* in the site's Members group.
It is also what oversharing reports flag, and it gives every internal test user access to the files.

**In the portal:** open the site → **Settings** (gear) → **Site permissions** → **Add members** → **Add members to group** →
add *Everyone except external users* to the Members group.

<details>
<summary>PowerShell alternative</summary>

```powershell
./scripts/03-Configure-Oversharing-Demo.ps1 `
  -SiteUrl "https://<tenant>.sharepoint.com/sites/AI-Playground-Demo" `
  -UseEveryoneExceptExternalUsers `
  -IUnderstandThisCreatesIntentionalOversharing
```

To use a specific group instead, pass `-BroadPrincipalLoginName "c:0t.c|tenant|<group-object-id>"`.
</details>

![Members group with Everyone except external users](images/part-2/p2-05-site-members-broad-group.png)
*SharePoint: Everyone except external users in the Members group.*

## Step 5: Label the strategy note

**In the portal:** Purview portal → **Information Protection** → **Sensitivity labels**. Create the demo labels from
[`policies/sensitivity-labels-demo-taxonomy.md`](../../policies/sensitivity-labels-demo-taxonomy.md) and publish them to the demo users
with a label policy. Publishing can take up to 24 hours. Label names differ between tenants (for example *General* instead of *Internal*):
map the taxonomy to the labels that already exist.

![Demo sensitivity labels](images/part-2/p2-06-purview-labels.png)
*Microsoft Purview portal: the demo label taxonomy.*

<details>
<summary>PowerShell alternative</summary>

```powershell
./scripts/08-Connect-CompliancePowerShell.ps1 -AdminUpn "admin@<tenant>.onmicrosoft.com"

New-Label -Name "Demo-Confidential" -DisplayName "Confidential" -Tooltip "Business data that must not leave the company."
New-LabelPolicy -Name "Demo label policy" -Labels "Demo-Confidential" -ExchangeLocation All
```

Create the other labels the same way. Check the syntax in your tenant with `Get-Command New-Label -Syntax`.
</details>

Then apply **Confidential** to `Strategy/Internal_Strategy_Note.docx`: select the file → **Details** (or open it in Word for the web) → **Sensitivity**.
Labels work on Office and PDF files only, which is why the kit includes a Word copy of the `.txt` note.
If *Confidential* has sublabels in your tenant (as in the default label set), you can't apply the parent label: pick a sublabel such as
**Confidential › All Employees**.

![Strategy note labeled Confidential](images/part-2/p2-07-file-labeled-confidential.png)
*SharePoint: the labeled strategy note.*

## Step 6: Prepare the paste event

The browser controls check the **text** that is pasted, not the label of the file it came from. So the paste test uses
`Finance/Supplier_Payment_Details.txt`: its public test values match the built-in *Credit Card Number* and
*International Banking Account Number (IBAN)* types. Check the detection first:

```powershell
Connect-IPPSSession -UserPrincipalName "admin@<tenant>.onmicrosoft.com"
(Test-DataClassification -TextToClassify (Get-Content ./sample-data/generated/Finance/Supplier_Payment_Details.txt -Raw)).ClassificationResults |
  Where-Object Count -gt 0 | Select-Object ClassificationName, ConfidenceLevel, Count | Format-Table
```

![Test-DataClassification output](images/part-2/p2-08-test-dataclassification.png)
*PowerShell 7: the test file matches Credit Card Number and IBAN.*

> [!NOTE]
> Your classification results can differ from the screenshot. Microsoft updates the built-in sensitive information types, so the
> list of matches, the confidence levels and the counts can change between tenants and over time. In the validation run the same
> text also matched *Japanese My Number Personal*, a false positive. What matters for the demo is that *Credit Card Number* and
> *IBAN* match with high confidence; if they don't, adjust the DLP rule to the types that do match in your tenant.

Configure the Edge policy from the [Part 5 walkthrough, step 4](part-5-respond.md#step-4-block-sensitive-prompts-in-microsoft-edge-for-business),
then run the paste test:

1. On the Intune-managed test device, open `Supplier_Payment_Details.txt` and copy its content.
2. In Microsoft Edge, signed in with the work account, open chatgpt.com and **sign in to ChatGPT** (a free account is enough).
3. Paste the content into the prompt and send it.

Sign in to the AI app before the test. Signed-out ChatGPT sends the prompt form-encoded (`Visa+4111+1111…`), Purview finds no
sensitive information in that form, and the prompt goes through. The same text from a signed-in session is blocked.
Use ChatGPT for the demo. In the validation tenant Gemini wasn't blocked, even signed in: it sent the prompt to
`geminiweb-pa.clients6.google.com`, an address the Edge policy didn't inspect. The audit-only *DSPM for AI* policy still logged the paste.
Endpoint DLP does block it, see [Part 5 walkthrough, step 5](part-5-respond.md#step-5-optional-add-endpoint-dlp-for-gemini-and-other-browsers).

Browser DLP only enforces the supported AI apps (for example ChatGPT, Gemini, DeepSeek); Claude is not on that list.
If the paste isn't blocked, check that no older DLP policy overrides the demo policy
(see [Part 5 walkthrough, step 4](part-5-respond.md#step-4-block-sensitive-prompts-in-microsoft-edge-for-business)).

![Paste blocked in Edge](images/part-2/p2-09-edge-paste-blocked.png)
*Microsoft Edge for Business: the prompt is blocked before it is sent.*

If the paste goes through, see [If the paste isn't blocked](part-5-respond.md#if-the-paste-isnt-blocked) in the Part 5 walkthrough.

## Step 7: Store the secret correctly

The remediation story moves the key to Key Vault. Create the fake secret now so you can show it later:

```powershell
./scripts/07-Create-Sample-KeyVault-Secret.ps1 -KeyVaultName "<keyVaultName>"
```

---

Next: [Part 3 walkthrough: discover the risk with DSPM](part-3-find-the-problem.md)
