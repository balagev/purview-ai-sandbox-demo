# Screenshot shot list

Take these screenshots while you build and run the demo. Save each one as `images/part-N/<ID>.png`.
**Blog** means the screenshot is also used in the article (as a WebP copy). The others appear only in the walkthrough.
Menu paths are as of December 2026 and can differ slightly in your tenant.

**Status:** 33 of 42 screenshots done (✅ = the image is in `images/`).

Before you start, read the conventions in the [walkthrough README](README.md) (window size, redaction, captions).

## Part 2: Build the scenario

| Done | ID | Where | What to show | Blog |
| --- | --- | --- | --- | --- |
| ✅ | `p2-01-azure-resource-group` | Azure portal → Resource groups → your demo resource group (for example `rg-purview-ai-sandbox-demo`) → Overview | The deployed resources: storage account, Key Vault, Log Analytics workspace | |
| ✅ | `p2-02-storage-containers` | Azure portal → storage account → Data storage → Containers | The four containers: `sandbox-docs`, `rag-datasets`, `fine-tune`, `security-logs` | |
| ✅ | `p2-03-sharepoint-site-library` | SharePoint → AI Playground Demo site → Documents | The library with the folders HR, Finance, Strategy, RAG-Datasets, FineTune, Config, Logs | ✔ |
| ✅ | `p2-04-config-file-fake-key` | SharePoint → Documents → Config → `fake_api_key_config.json` (preview) | The fake API key and the fake connection string in the file | ✔ |
| ✅ | `p2-05-site-members-broad-group` | SharePoint → AI Playground Demo → Settings (gear) → Site permissions | *Everyone except external users* in the Members group (the intentional oversharing) | ✔ |
| ✅ | `p2-06-purview-labels` | Purview portal → Information Protection → Sensitivity labels | The label list (Public, General, Confidential and Highly Confidential with their sublabels; names vary by tenant) | |
| ✅ | `p2-07-file-labeled-confidential` | SharePoint → Documents → Strategy (Sensitivity column visible) | `Internal_Strategy_Note.docx` with a Confidential label, for example *Confidential › All Employees* (`.txt` files can't be labeled) | |
| ✅ | `p2-08-test-dataclassification` | PowerShell 7 (Security & Compliance) | `Test-DataClassification` output for `Supplier_Payment_Details.txt`: Credit Card Number and IBAN | |
| ✅ | `p2-09-edge-paste-blocked` | Microsoft Edge for Business on the test device → chatgpt.com | The block message when pasting the supplier payment details into the prompt (same image as `p5-05`). Needs a working Edge or Endpoint DLP block, see *If the paste isn't blocked* in the Part 5 walkthrough | ✔ |

## Part 3: Discover the risk with DSPM

| Done | ID | Where | What to show | Blog |
| --- | --- | --- | --- | --- |
| ✅ | `p3-01-dspm-posture-objectives` | Purview portal → DSPM → Posture | The data security objectives, with *Prevent oversharing of sensitive data* visible | ✔ |
| ✅ | `p3-02-dra-create-custom` | Purview portal → DSPM → Discover → Data risk assessments → Create custom assessment | The wizard with the AI Playground Demo site selected as the data source | |
| ✅ | `p3-03-dra-results-site` | DSPM → Discover → Data risk assessments → custom assessment → AI Playground Demo | The site flyout with sensitive items and sharing details (Overview or Monitor tab) | ✔ |
| ✅ | `p3-04-credential-match` | Purview portal → Information Protection → Explorers → Data explorer (the new name of Content explorer; the portal still shows both) → Sensitive info types → *SQL Server Connection String* → SharePoint → AI Playground Demo → Config | `app-connection-strings.txt` listed as a match (the `.json` file is never scanned) | ✔ |
| ✅ | `p3-05-activity-explorer-ai` | DSPM → Discover → Activity explorer → AI activities tab | The paste attempt to the AI site with *DLP rule matched* (an audit-only policy is enough for this shot) | ✔ |
| ✅ | `p3-06-ai-observability` | DSPM → AI observability | The agent inventory (if no agents exist in the demo tenant, skip this shot and say so in the article) | ✔ |
| ✅ | `p3-07-site-access-powershell` | PowerShell 7 terminal | Output of the *PowerShell alternative* in the walkthrough (members of the site's Members group) | |

## Part 4: Investigate with Security Copilot

| Done | ID | Where | What to show | Blog |
| --- | --- | --- | --- | --- |
| ⬜ | `p4-01-copilot-availability` | Security Copilot portal (securitycopilot.microsoft.com) → Settings → Plugins | The Microsoft Purview plugin turned on | |
| ⬜ | `p4-02-dlp-alert-copilot-summary` | Purview portal → Data loss prevention → Alerts → the AI Playground alert | The embedded Security Copilot summary of the alert | ✔ |
| ⬜ | `p4-03-copilot-risk-summary` | Security Copilot standalone → prompt 1 from `copilot-prompts/security-copilot-prompts.md` | The risk summary for the AI Playground site | ✔ |
| ⬜ | `p4-04-copilot-timeline` | Security Copilot standalone → prompt 2 | The reconstructed timeline | ✔ |
| ⬜ | `p4-05-triage-agent-setup` | Purview portal → Agents → Explore agents → DLP Triage Agent | The agent settings page (schedule, alert timeframe) | |
| ⬜ | `p4-06-triage-agent-queue` | Purview portal → Data loss prevention → Alerts → toggle *Alert Triage Agent* | The *Needs attention* / *Less urgent* categories with an alert from a supported location such as SharePoint (not the Edge alert) | ✔ |
| ✅ | `p4-07-defender-incident` | Defender portal → Investigation & response → Incidents & alerts → Incidents, filter *Service source: Data Loss Prevention* | The incident created from the demo DLP alert | ✔ |
| ✅ | `p4-07a-alert-tuning-dlp` | Defender portal → Settings → Microsoft Defender XDR → Alert tuning | The built-in rule *Set-As-Behavior - Data Loss Prevention (DLP) Alerts* with status *Disabled* (without this, DLP alerts never reach the Defender incident queue) | |
| ✅ | `p4-08-advanced-hunting-kql` | Defender portal → Investigation & response → Hunting → Advanced hunting | `kql/07-sharepoint-ai-playground-activity-defender.kql` with results | |

## Part 5: Respond and enforce guardrails

| Done | ID | Where | What to show | Blog |
| --- | --- | --- | --- | --- |
| ✅ | `p5-01-remediation-whatif` | PowerShell 7 terminal | `06-Restrict-AIPlayground-Access.ps1 -WhatIfMode` output | |
| ⬜ | `p5-02-site-members-after` | SharePoint → AI Playground Demo → Site permissions | The Members group after remediation: approved group only | ✔ |
| ✅ | `p5-03-keyvault-secret` | Azure portal → Key Vault → Objects → Secrets | `demo-openai-key-fake` stored in Key Vault | |
| ✅ | `p5-04a-cloud-apps-scope` | DLP policy wizard → **Apps** step | *All unmanaged AI apps* with the pilot group, and **Edge for Business** as the enforcement location | |
| ✅ | `p5-04b-rule-conditions` | DLP policy wizard → **Advanced DLP rules** → edit the rule | Conditions: Credit Card Number and IBAN | |
| ✅ | `p5-04b2-rule-activities-actions` | Same rule, scrolled down | Activities (text and file sharing to cloud or AI apps) and the **Block** action | |
| ✅ | `p5-04c-policy-mode` | DLP policy wizard → **Policy mode** | *Run the policy in simulation mode* selected | |
| ✅ | `p5-04c2-policy-mode-on` | DLP policy → edit → **Policy mode** | *Turn the policy on immediately* selected (needed for the block test) | |
| ✅ | `p5-04-dlp-policy-edge-ai` | Purview portal → Data loss prevention → Policies → the Edge AI policy | The policy summary: Edge for Business, *All unmanaged AI apps*, text and file sharing blocked, policy mode | ✔ |
| ✅ | `p5-05-edge-paste-blocked` | Edge for Business on the test device → chatgpt.com | The block message in the browser | ✔ |
| ✅ | `p5-06-endpoint-dlp-paste` | **Optional, skip if the test devices aren't onboarded to Purview or the tenant has no Endpoint DLP license (not in the E5 developer subscription).** Purview portal → Data loss prevention → Policies → the Devices policy → edit the rule → *Paste to supported browsers* → **Edit** | The *Generative AI Websites* group set to *Block* | |
| ✅ | `p5-07-activity-explorer-event` | Purview portal → DSPM → Discover → Activity explorer | The blocked event with user, app and matched SIT (needs a working block) | ✔ |
| ⬜ | `p5-08-copilot-remediation-plan` | Security Copilot → prompt 6 (remediation plan) | The generated remediation plan | |
| ✅ | `p5-09-endpoint-dlp-block-gemini` | **Optional, same requirements as `p5-06`.** Edge on the onboarded test device → gemini.google.com | The Endpoint DLP block message after the paste, with the empty prompt | ✔ |
| ✅ | `p5-09a-endpoint-dlp-block-chatgpt` | Same device → chatgpt.com, signed out | The block message, with the *Log in* button visible | |

## Part 6: Architecture

| Done | ID | Where | What to show | Blog |
| --- | --- | --- | --- | --- |
| ✅ | `p6-01-entra-agent-identities` | Microsoft Entra admin center → Agent ID → All agent identities | The list of agent identities (only if agents exist in the tenant) | ✔ |
| ⬜ | `p6-02-ai-observability-policies` | Purview portal → DSPM → AI observability → an agent | The policies that govern the agent (reuse `p3-06` if there is only one agent). Needs an Agent 365 license or trial for your own agents; skipped in the test tenant | |

## Things to verify while capturing

- **Credential detection:** in the validation run, the fake connection string matched *SQL Server Connection String* (High) with
  `Test-DataClassification`. In SharePoint only `app-connection-strings.txt` is classified, because SharePoint does not parse `.json`
  files. The password must end with `"` or `;`, otherwise the type doesn't match. The fake OpenAI key
  matched nothing. If your tenant shows a different SIT, update the article caption.
- **Paste to browser:** Endpoint DLP and Edge evaluate the pasted *text* against sensitive information types, not the label of the
  source file. Use `Finance/Supplier_Payment_Details.txt` (Credit Card Number and IBAN), and paste into a supported AI app such as ChatGPT, **signed in** to the app: signed-out ChatGPT sends the prompt form-encoded, Purview finds no match in it and allows it. This applies to the Edge policy only: Endpoint DLP blocks the paste itself, so it also works signed out (see `p5-09a`).
- **Existing policies:** before the paste test, review the DLP policies already in the tenant. An older Endpoint DLP policy
  (for example a one-click *DSPM for AI* policy that only audits) takes priority over the Edge policy and stops the block message.
- **Reset:** after the remediation shots in Part 5, run `scripts/09-Reset-Demo.ps1` if you need to retake Part 2 or Part 3 shots.
- **Security Copilot:** confirm that Security Copilot is available in the tenant before Part 4 (included in Microsoft 365 E5/E7, or provisioned SCUs).
  Shots `p4-01` to `p4-06` and `p5-08` depend on it.
- **Defender data:** `p4-07` needs the built-in *Set-As-Behavior - Data Loss Prevention (DLP) Alerts* alert tuning rule turned off (see `p4-07a`) and a fresh paste after that. `p4-08` needs the Microsoft 365 connector of Defender for Cloud Apps with the **Microsoft 365 activities** component turned on (users/groups and files alone leave `CloudAppEvents` empty).
- **Agents:** `p3-06`, `p6-01` and `p6-02` need AI agents in the tenant. AI observability (Agent 365) also lists catalog agents, but Entra agent identities created by hand or Foundry agents without the Agent 365 integration may be missing from it.
- **Order:** take the Part 2 and Part 3 shots first, while the tenant is in its "broken" state. Start the custom data risk assessment early:
  assessment results and data explorer indexing can take a few days. Then take the Part 5 remediation shots, and run
  `scripts/09-Reset-Demo.ps1` if you need to retake earlier shots.
