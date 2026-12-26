# Part 5 walkthrough: Respond and enforce guardrails

Companion to *Responding to AI data risks* (Part 5, coming soon on [balagev.eu](https://balagev.eu)).
You fix the AI Playground and put the guardrails in place: checked detection, restricted access,
the secret moved to Key Vault, and DLP for AI apps in Microsoft Edge for Business and on the endpoint.

**Before you start:** complete the [Part 2 walkthrough](part-2-build-the-scenario.md). For the browser test you need an Intune-managed
Windows test device with Microsoft Edge signed in with a work account; for the optional Endpoint DLP step the device must also be onboarded to Purview.

[← Part 4 walkthrough](part-4-investigate.md) · [Walkthrough index](README.md) · [Part 6 →](part-6-architecture.md)

---

## Step 1: Check what DLP will detect

Browser and endpoint controls evaluate the pasted text itself, not the label of the file it came from. Make sure the test data matches
a sensitive information type before you build the policy:

**In the portal:** Purview portal → **Data loss prevention** → **Classifiers** → **Sensitive info types** → *Credit Card Number* →
**Test** → upload `Finance/Supplier_Payment_Details.txt`.

**In PowerShell:** `Test-DataClassification`, as shown in [Part 2 walkthrough, step 6](part-2-build-the-scenario.md#step-6-prepare-the-paste-event).

## Step 2: Restrict access to the AI Playground

Run the remediation script in WhatIf mode first:

```powershell
./scripts/06-Restrict-AIPlayground-Access.ps1 `
  -TenantName "<tenant>" `
  -SiteUrl "https://<tenant>.sharepoint.com/sites/AI-Playground-Demo" `
  -ApprovedPrincipalLoginName "ai-developers@<tenant>.onmicrosoft.com" `
  -RemoveEveryoneExceptExternalUsers `
  -WhatIfMode
```

![WhatIf output](images/part-5/p5-01-remediation-whatif.png)
*PowerShell 7: the remediation script in WhatIf mode.*

Run it again without `-WhatIfMode` to apply the changes.

**In the portal instead:** site → **Settings** (gear) → **Site permissions** → remove *Everyone except external users* from Members and add the
approved developer group. Then SharePoint admin center → **Active sites** → *AI Playground Demo* → **Sharing** → **Only people in your organization**.

<!-- pending-screenshot images/part-5/p5-02-site-members-after.png | Members after remediation | *SharePoint: only the approved group has access.* -->

## Step 3: Move the secret to Key Vault

Delete `Config/fake_api_key_config.json` and `Config/app-connection-strings.txt` from the site (in a real incident you would also rotate the key) and keep the secret in
Key Vault instead. If you skipped it in Part 2:

```powershell
./scripts/07-Create-Sample-KeyVault-Secret.ps1 -KeyVaultName "<keyVaultName>"
```

![Secret in Key Vault](images/part-5/p5-03-keyvault-secret.png)
*Azure portal: the fake secret stored in Key Vault.*

## Step 4: Block sensitive prompts in Microsoft Edge for Business

Purview portal → **Data loss prevention** → **Policies** → **+ Create policy** → **Inline web traffic** →
**Categories: Custom** → **Regulations: Custom policy**:

1. Name: *DEMO - Block sensitive data to unmanaged AI apps in Edge* (policies can't be renamed later).
2. Apps: **+ Add cloud apps** → **Adaptive app scopes** → **All unmanaged AI apps** → **Add**. Then **Edit scope** →
   **Include only specific** → add your pilot group of demo users.
3. Where to enforce: **Edge for Business**.
4. Rules: **Create or customize advanced DLP rules** → **+ Create rule**. Condition: **Content contains** → **Sensitive info types** →
   *Credit Card Number* and *International Banking Account Number (IBAN)*.
5. Action: **Restrict browser and network activities** → **Text sent to or shared with cloud or AI apps: Block** and
   **File uploaded to or shared with cloud or AI app: Block**.
6. Incident reports: turn on **Send an alert to admins when a rule match occurs** (the Part 4 investigation needs alerts).
7. Mode: **Run the policy in simulation mode** first, check activity explorer, then **Turn it on**. Simulation mode doesn't block,
   so the block message in the next screenshot needs the policy turned on.

![Apps step: All unmanaged AI apps and Edge for Business](images/part-5/p5-04a-cloud-apps-scope.png)
*Microsoft Purview portal: where the policy applies.*

![Rule conditions](images/part-5/p5-04b-rule-conditions.png)
*Microsoft Purview portal: the rule matches Credit Card Number and IBAN.*

![Rule activities and actions](images/part-5/p5-04b2-rule-activities-actions.png)
*Microsoft Purview portal: text and file sharing to AI apps is blocked.*

![Policy mode: simulation](images/part-5/p5-04c-policy-mode.png)
*Microsoft Purview portal: start in simulation mode.*

![Policy mode: on](images/part-5/p5-04c2-policy-mode-on.png)
*Microsoft Purview portal: turn the policy on for the block test.*

Saving the policy makes the Microsoft Edge management service create the Edge configuration policies, Intune policies and
security groups that activate it (this needs the Edge and Intune administrator roles). If Purview shows a sync error, resync in the
Microsoft 365 admin center → **Settings** → **Microsoft Edge** → **Monitoring** → **Microsoft Purview DLP protections** → **Sync now**.
In block mode, included users can't open other browsers (and some AI apps in Chrome) on managed devices, so keep the scope to a pilot group.

> [!IMPORTANT]
> **Review the DLP policies that already exist in the tenant before you test.** Older policies can win over the demo policy.
> Endpoint DLP policies take priority over Edge for Business policies when both cover the same user and activity, so an older
> Endpoint DLP policy that only *audits* pastes to AI sites stops the demo policy from blocking. The one-click *DSPM for AI* policies
> (for example *DSPM for AI: Detect sensitive info added to AI sites*) are a common case: they cover all users and all devices.
> Exclude the demo users from such policies, or delete the policies if the tenant is only for testing. Check the remaining
> auto-labeling policies and custom sensitive info types as well, so that they don't add noise to activity explorer and data explorer.

Check the prerequisites in Microsoft's guide:
[Help prevent sharing via Microsoft Edge for Business to unmanaged AI apps](https://learn.microsoft.com/purview/dlp-create-policy-block-to-ai-via-edge).

![DLP policy for AI apps in Edge](images/part-5/p5-04-dlp-policy-edge-ai.png)
*Microsoft Purview portal: the Edge for Business policy for unmanaged AI apps.*

Test it: on the test device, copy the content of `Supplier_Payment_Details.txt`, open chatgpt.com in Edge, **sign in to ChatGPT**,
paste the text into the prompt and send it. Policy changes can take about an hour to reach the device.

![Paste blocked in Edge](images/part-5/p5-05-edge-paste-blocked.png)
*Microsoft Edge for Business: the prompt is blocked before it leaves the browser.*

### If the paste isn't blocked

In the validation tenant (Microsoft 365 E5 developer subscription) the same paste went through for days before it was blocked.
Two things were misleading:

- **Signed-out ChatGPT.** Without a ChatGPT account, the prompt is sent form-encoded (`Visa+4111+1111…`, `%0A` for line breaks).
  Edge did send it to Purview for a verdict, but Purview found no sensitive information in that form and allowed it.
  `Test-DataClassification` confirms it: the encoded text matches nothing, the decoded text matches *Credit Card Number* and *IBAN*
  with high confidence. Microsoft notes that some AI apps, including ChatGPT, can send content in encoded form. After signing in to
  ChatGPT, the same paste was blocked.
- **No *Cloud* rows in `edge://policy`.** The Purview settings for Edge didn't appear in `edge://policy` at all, not even after the
  block worked. An empty list of cloud policies doesn't mean that the browser didn't receive the Purview policy.

One app wasn't blocked at all:

- **Gemini.** Signed in or not, Gemini sent the prompt to `geminiweb-pa.clients6.google.com`, and Edge never asked Purview
  for a verdict on that request. The list of app addresses comes from Microsoft's app catalog, so you can't add the new
  address yourself. Activity explorer still showed the paste (*PastedToBrowser*) from the audit-only *DSPM for AI* policy.
  To stop Gemini anyway, block the paste on the device with Endpoint DLP (step 5), or block the app
  itself: mark Gemini as *Unsanctioned* in Defender for Cloud Apps (enforced through Defender for Endpoint), or add it to
  the Edge `URLBlocklist` policy in Intune. Both of these block the whole app, not only sensitive content.

> [!NOTE]
> **Endpoint DLP is the better fix for Gemini.** It checks the text at the moment of the paste, before the app sends anything, so
> the address and the encoding of the request don't matter. In a second test tenant with full Microsoft 365 E5 licenses it blocked
> the same paste in Gemini and in signed-out ChatGPT, the two cases that the Edge policy missed. See step 5.

Check these points, roughly in this order:

1. **Policy mode:** the policy is **turned on**. Simulation mode never blocks.
2. **Scope:** the user on the test device is in the pilot group of the *All unmanaged AI apps* scope.
3. **Browser profile:** Edge is signed in with the work account (Edge for Business), not a personal or guest profile.
4. **Device and service:** the device is Intune-managed, and the Edge management service has created its policies: Microsoft 365
   admin center → **Settings** → **Microsoft Edge** → **Configuration policies** lists two *Purview - …* policies, and the security group
   *Purview DLP browser protection - included users* contains the test user. The Edge management service needs an admin with the
   **Edge Administrator** role to create and update these; it can take up to a day. Check the sync status under **Monitoring** →
   **Microsoft Purview DLP protections**, and restart Edge after every sync. Don't rely on `edge://policy` here (see above).
5. **Billing:** Purview pay-as-you-go billing is linked to an Azure subscription (Purview portal → **Settings** → **Account** →
   **Azure resource links**). DLP for unmanaged AI apps in the browser is billed as *Data Security for Gen AI Applications*.
6. **Competing policies:** an older Endpoint DLP or one-click *DSPM for AI* policy that only audits can win over the Edge policy
   (see the note above). In activity explorer, an *audit* event for the paste points to this.
7. **App:** use ChatGPT and sign in to it. Signed-out ChatGPT sends the prompt form-encoded, and Gemini isn't inspected
   (see above).
8. **Time:** allow at least an hour, sometimes more, after every policy change.

If activity explorer shows no event at all, the policy hasn't reached the device yet.

## Step 5 (optional): Add Endpoint DLP for Gemini and other browsers

For devices onboarded to Purview, Endpoint DLP covers Edge, Chrome and Firefox (Chrome and Firefox need the Purview extension).
It also closes the gaps from step 4: Gemini and signed-out ChatGPT.
Skip this step if your test devices aren't onboarded to Purview. Check the onboarded devices in Purview portal → **Settings** →
**Device onboarding** → **Devices**.
Remember that an Endpoint DLP policy takes priority over the Edge for Business policy from step 4 for the same users and activities:
if both apply, use **Block** (or **Block with override**) here too, or the Edge block message won't appear.

1. Purview portal → **Data loss prevention** → **Policies** → **+ Create policy** → **Enterprise applications & devices** →
   **Categories: Custom** → **Regulations: Custom policy** → **Admin units: Full directory** → location **Devices** only,
   scoped to your pilot user or group.
2. Rule: **Content contains** → *Credit Card Number* and *IBAN*. Action: **Audit or restrict activities on devices** →
   **Paste to supported browsers**. Leave the main setting **Off**: it applies to every other website.
3. Under the same action, add a sensitive service domain group restriction: the built-in **Generative AI Websites** group with **Block**.
   Microsoft maintains this group, so you don't need your own list of AI sites.
4. Turn the policy on and wait until its **Policy sync status** is *Sync completed*. In the test this took about an hour, and a paste
   before that went through. The device can need some more time to get the policy; restart Edge before you test.

![Endpoint DLP paste rule](images/part-5/p5-06-endpoint-dlp-paste.png)
*Microsoft Purview portal: pasting to the Generative AI Websites group is blocked.*

Test it: on the onboarded device, copy the content of `Supplier_Payment_Details.txt` and paste it into the prompt on gemini.google.com
and chatgpt.com. You don't need to sign in or send the prompt. The block message appears within a few seconds, and the prompt stays empty.

![Paste blocked in Gemini](images/part-5/p5-09-endpoint-dlp-block-gemini.png)
*Microsoft Edge with Endpoint DLP: the paste into Gemini is blocked.*

![Paste blocked in signed-out ChatGPT](images/part-5/p5-09a-endpoint-dlp-block-chatgpt.png)
*Microsoft Edge with Endpoint DLP: the paste is blocked in ChatGPT, even without signing in.*

> [!WARNING]
> **Endpoint DLP needs its own license.** It's included in Microsoft 365 E5, Microsoft 365 E5 Compliance (Microsoft Purview Suite)
> and Microsoft 365 Business Premium, but **not in the Microsoft 365 E5 developer subscription**. Without it, the **Devices** location
> doesn't appear in the policy wizard, an existing Devices policy can't be edited in the portal, and the `-EndpointDlpLocation` and
> `-EndpointDlpRestrictions` parameters are missing in PowerShell, even for a Global Administrator with the Compliance Administrator role.
> A Defender for Endpoint or Enterprise Mobility + Security trial doesn't add it. That's why the screenshots in this step come from
> a second test tenant with full Microsoft 365 E5 licenses. In the developer tenant, the only Endpoint DLP policy
> was the one-click *DSPM for AI: Detect sensitive info added to AI sites* policy, which DSPM for AI creates itself.
> It audits pastes to AI sites, so the paste shows up in activity explorer as a *DLP rule match*, but it can't be switched to block.


<details>
<summary>PowerShell alternative: a simulation policy for the leaked credential</summary>

The Edge and endpoint browser settings above are portal-only. You can create the SharePoint and OneDrive part of the guardrail
(credentials stored in files) with Security & Compliance PowerShell:

```powershell
./scripts/08-Connect-CompliancePowerShell.ps1 -AdminUpn "admin@<tenant>.onmicrosoft.com"

New-DlpCompliancePolicy -Name "DEMO - Credentials in AI workspaces" `
  -SharePointLocation "https://<tenant>.sharepoint.com/sites/AI-Playground-Demo" `
  -Mode TestWithoutNotifications

New-DlpComplianceRule -Name "DEMO - Block access to files with credentials" `
  -Policy "DEMO - Credentials in AI workspaces" `
  -ContentContainsSensitiveInformation @{ Name = "SQL Server Connection String"; minCount = "1" } `
  -BlockAccess $true `
  -GenerateAlert "admin@<tenant>.onmicrosoft.com"
```

Use the credential SIT that matched in the Part 3 walkthrough, and check the syntax with `Get-Command New-DlpComplianceRule -Syntax`.
See also [`policies/purview-dlp-ai-edge-policy-template.ps1`](../../policies/purview-dlp-ai-edge-policy-template.ps1).
</details>

## Step 6: Check the result

DSPM → **Discover** → **Activity explorer**. Filter on the demo user: you should see the blocked text upload or paste,
the app and the matched SIT.

![Activity explorer event](images/part-5/p5-07-activity-explorer-event.png)
*Microsoft Purview portal: the blocked event in activity explorer.*

Finally, run prompt 6 (remediation plan) from
[`copilot-prompts/security-copilot-prompts.md`](../../copilot-prompts/security-copilot-prompts.md) to document the response.

<!-- pending-screenshot images/part-5/p5-08-copilot-remediation-plan.png | Security Copilot remediation plan | *Security Copilot: the remediation plan.* -->

## Step 7: Reset for the next run

Remediation is one-way. To run the demo again, restore sharing and the intentional oversharing:

```powershell
./scripts/09-Reset-Demo.ps1 -TenantName "<tenant>" `
  -SiteUrl "https://<tenant>.sharepoint.com/sites/AI-Playground-Demo" `
  -ApprovedPrincipalLoginName "ai-developers@<tenant>.onmicrosoft.com" `
  -IUnderstandThisCreatesIntentionalOversharing
```

---

Next: [Part 6: architecture screens](part-6-architecture.md)
