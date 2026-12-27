# Part 4 walkthrough: Investigate with Security Copilot

Companion to *From signals to storyline* (Part 4, coming soon on [balagev.eu](https://balagev.eu)).
You turn the scattered signals from Parts 2 and 3 into one investigation: embedded Security Copilot in Purview,
the standalone Security Copilot prompts, the DLP Triage Agent, the Defender incident view and Advanced hunting.

**Before you start:** the DLP policies from the [Part 5 walkthrough](part-5-respond.md) must have produced at least one alert,
and Security Copilot must be available in the tenant (included with Microsoft 365 E5/E7, or provisioned Security Compute Units).

[← Part 3 walkthrough](part-3-find-the-problem.md) · [Walkthrough index](README.md) · [Part 5 walkthrough →](part-5-respond.md)

---

## Step 1: Check Security Copilot

Open [securitycopilot.microsoft.com](https://securitycopilot.microsoft.com) → **Settings** → **Plugins** and make sure
**Microsoft Purview** is turned on.

<!-- pending-screenshot images/part-4/p4-01-copilot-availability.png | Security Copilot plugins | *Security Copilot: the Microsoft Purview plugin.* -->

## Step 2: Summarize the DLP alert in Purview

Purview portal → **Data loss prevention** → **Alerts** → open the alert for the AI Playground paste or file events →
use the **Security Copilot** summary in the alert pane.

<!-- pending-screenshot images/part-4/p4-02-dlp-alert-copilot-summary.png | Embedded Security Copilot summary | *Microsoft Purview portal: Security Copilot summarizes the DLP alert.* -->

## Step 3: Build the storyline with prompts

In the standalone Security Copilot portal, run the prompts from
[`copilot-prompts/security-copilot-prompts.md`](../../copilot-prompts/security-copilot-prompts.md) in order.
Replace the placeholders with your site URL and demo user.

1. Initial risk summary
2. Timeline reconstruction
3. DLP event summary
4. Exposed secret assessment
5. Intent assessment
6. Remediation plan (used again in Part 5)

<!-- pending-screenshot images/part-4/p4-03-copilot-risk-summary.png | Risk summary | *Security Copilot: risk summary for the AI Playground.* -->

<!-- pending-screenshot images/part-4/p4-04-copilot-timeline.png | Timeline | *Security Copilot: the reconstructed timeline.* -->

> [!TIP]
> Output depends on the enabled plugins and on what was logged. Run the flow once before you present, and keep these screenshots as a fallback.

## Step 4: Turn on the DLP Triage Agent

Purview portal → **Agents** → **Explore agents** → **Triage Agent in Data Loss Prevention** → set it up:
choose the policies, the alert timeframe, and whether it runs on a schedule. Then select **Start**.

<!-- pending-screenshot images/part-4/p4-05-triage-agent-setup.png | Triage agent setup | *Microsoft Purview portal: DLP Triage Agent settings.* -->

When the agent has run, go to **Data loss prevention** → **Alerts** and switch the toggle to **Alert Triage Agent**.
Alerts are grouped into **Needs attention**, **Less urgent** and **Not categorized**.

> [!NOTE]
> The agent triages alerts from Exchange, SharePoint, OneDrive, Teams and devices, and only from policies that are turned on, not from
> simulation mode. Device alerts also need [evidence collection for file activities](https://learn.microsoft.com/purview/dlp-copy-matched-items-learn).
> The Edge for Business policy from Part 5 isn't on the list, so don't expect its alert in the triaged queue.

<!-- pending-screenshot images/part-4/p4-06-triage-agent-queue.png | Triage agent queue | *Microsoft Purview portal: the alert queue sorted by the Triage Agent.* -->

## Step 5: See the incident in Defender

Defender portal → **Investigation & response** → **Incidents & alerts** → **Incidents** → **Filters** →
**Service source: Data Loss Prevention**. Related DLP alerts are grouped into one incident.

> [!IMPORTANT]
> **No DLP incident at all?** Since October 2026 a built-in alert tuning rule, *Set-As-Behavior - Data Loss Prevention (DLP) Alerts*,
> turns DLP signals into behaviors in Defender XDR: the alerts stay in the Purview portal, but no alert or incident appears in Defender.
> The signals show up only in Advanced hunting (`BehaviorInfo`, `BehaviorEntities`). Turn the rule off in Defender portal →
> **Settings** → **Microsoft Defender XDR** → **Alert tuning**, wait an hour or more, then repeat the paste from Part 5: the rule change doesn't apply to
> earlier signals. See [Investigate DLP alerts with Microsoft Defender XDR](https://learn.microsoft.com/defender-xdr/dlp-investigate-alerts-defender).

![Alert tuning with the DLP rule turned off](images/part-4/p4-07a-alert-tuning-dlp.png)
*Microsoft Defender portal: the built-in DLP alert tuning rule, turned off.*

![Defender incident](images/part-4/p4-07-defender-incident.png)
*Microsoft Defender portal: the DLP alert as an incident, with the matched sensitive info types.*

<details>
<summary>KQL alternative: Advanced hunting</summary>

Defender portal → **Investigation & response** → **Hunting** → **Advanced hunting**. Paste
[`kql/07-sharepoint-ai-playground-activity-defender.kql`](../../kql/07-sharepoint-ai-playground-activity-defender.kql)
to see the activity in the AI Playground (it uses `CloudAppEvents` and needs no Sentinel).
`CloudAppEvents` stays empty until the Microsoft 365 app connector has the **Microsoft 365 activities** component turned
on: Defender portal → **System** → **Settings** → **SaaS security** (formerly *Cloud Apps*) → **App Connectors** →
**Microsoft 365**. After you turn it on, activities from up to the past week appear within a few hours.
With Microsoft Defender for Endpoint, [`kql/02-dlp-ai-events-timeline.kql`](../../kql/02-dlp-ai-events-timeline.kql) adds the device-side timeline.

![Advanced hunting](images/part-4/p4-08-advanced-hunting-kql.png)
*Microsoft Defender portal: SharePoint activity in the AI Playground, from `CloudAppEvents` in Advanced hunting.*

</details>

---

Next: [Part 5 walkthrough: respond and enforce guardrails](part-5-respond.md)
