# Part 3 walkthrough: Discover the risk with DSPM

Companion to *Finding the problem* (Part 3, coming soon on [balagev.eu](https://balagev.eu)).
You use Data Security Posture Management (DSPM) in the Microsoft Purview portal to find what the security team finds in the story:
a sensitive data hotspot, oversharing, an exposed credential and AI-related activity.

**Before you start:** complete the [Part 2 walkthrough](part-2-build-the-scenario.md) and wait at least 24 hours,
so that audit and classification data is available. A custom data risk assessment can take up to 48 hours to show results.

[← Part 2 walkthrough](part-2-build-the-scenario.md) · [Walkthrough index](README.md) · [Part 4 walkthrough →](part-4-investigate.md)

---

## Step 1: Open DSPM and the objectives

Purview portal → **DSPM**. If this is the first visit, complete **Getting started** (turn on auditing and analytics if prompted).
The **Posture** page shows the data security objectives. On the **Prevent oversharing of sensitive data** card, select
**View remediation plan**: the first action is a data risk assessment, which you create in the next step. Skip
*Create a default sensitivity label*: a default label would label the demo files and hide the oversharing problem.

![DSPM objectives](images/part-3/p3-01-dspm-posture-objectives.png)
*Microsoft Purview portal, DSPM: data security objectives.*

## Step 2: Run a data risk assessment for the AI Playground

DSPM → **Discover** → **Data risk assessments** → **Create custom assessment**.

1. **Basic details:** name it *AI Playground Demo assessment*.
2. **Scan level:** keep **Source-level**. Item-level scanning needs a one-time Entra app setup and only flags items that have
   sharing links, which the demo doesn't use.
3. **Data sources:** SharePoint, then select the *AI Playground Demo* site.
4. **Review and run:** select **Save and run**. The wizard has no user selection: the assessment checks oversharing across all users.
5. Wait until the status shows **Completed**. This can take up to 48 hours.

![Create a custom data risk assessment](images/part-3/p3-02-dra-create-custom.png)
*Microsoft Purview portal: creating the custom assessment.*

Open the completed assessment and select the site. The flyout tabs show what was found (**Overview**, **Identify**),
how to fix it (**Protect**) and how the site is shared (**Monitor**).

![Data risk assessment results](images/part-3/p3-03-dra-results-site.png)
*Microsoft Purview portal: assessment results for the AI Playground.*

<details>
<summary>PowerShell alternative: who can access, who accessed</summary>

Data risk assessments have no PowerShell equivalent, but you can check the same two questions from the command line.

```powershell
# Who is in the site's Members group (PnP PowerShell)
Connect-PnPOnline -Url "https://<tenant>.sharepoint.com/sites/AI-Playground-Demo" -Interactive -ClientId $env:ENTRAID_APP_ID
$members = (Get-PnPWeb -Includes AssociatedMemberGroup).AssociatedMemberGroup
Get-PnPGroupMember -Group $members.Title | Select-Object Title, LoginName

# Who accessed files in the site in the last 14 days (Exchange Online PowerShell, audit log)
Connect-ExchangeOnline
Search-UnifiedAuditLog -StartDate (Get-Date).AddDays(-14) -EndDate (Get-Date) `
  -RecordType SharePointFileOperation -ResultSize 5000 |
  Where-Object { $_.AuditData -like "*AI-Playground-Demo*" } |
  Select-Object CreationDate, UserIds, Operations
```

![PowerShell output](images/part-3/p3-07-site-access-powershell.png)
*PowerShell 7: members of the site's Members group.*
</details>

## Step 3: Find the exposed credential

Purview portal → **Information Protection** → **Explorers** → **Data explorer**, the new name of content explorer (the portal still shows both).
To see file names you need the **Content Explorer List Viewer** and **Content Explorer Content Viewer** role groups, even as an administrator. Search the sensitive information types for the credential types
(in the test tenant, `Config/app-connection-strings.txt` matched *SQL Server Connection String*), then drill into the *AI Playground Demo* site.

![Credential match in data explorer](images/part-3/p3-04-credential-match.png)
*Microsoft Purview portal: the exported connection strings file matched the SQL Server Connection String SIT in data explorer.*

> [!NOTE]
> Credential SITs need an E5-level license. In the validation run the fake connection string matched *SQL Server Connection String*;
> the shortened fake OpenAI key matched nothing. Check your own tenant with `Test-DataClassification`.
> `fake_api_key_config.json` never shows up here: SharePoint does not parse `.json` files, so Purview never scans their content.
> A secret in a JSON, `.env` or similar config file stays invisible to data explorer (content explorer) and data risk assessments.
> Classification results can differ between tenants and over time, as Microsoft updates the built-in types.

## Step 4: See the AI activity

DSPM → **Discover** → **Activity explorer** → **AI activities** tab. Filter on the demo user and the last 7 days.
You should see the visit to the AI site and the paste attempt, with **DLP rule matched** once the Part 5 policies are in place.

![AI activities in activity explorer](images/part-3/p3-05-activity-explorer-ai.png)
*Microsoft Purview portal: AI activities in activity explorer.*

## Step 5: Check AI observability

DSPM → **AI observability**. This page lists AI agents with activity in the last 30 days, how many have sensitive interactions,
and the policies that govern them. The inventory comes from Agent 365 (*Powered by A365*), so even a demo tenant can list
hundreds of agents: catalog agents that any user can turn on are counted too (670 in the test tenant, none built for the demo).
Agents that exist only as Microsoft Entra agent identities don't necessarily appear here (see Part 6).

![AI observability](images/part-3/p3-06-ai-observability.png)
*Microsoft Purview portal: AI observability.*

---

Next: [Part 4 walkthrough: investigate with Security Copilot](part-4-investigate.md)
