# Security Copilot prompts: AI Sandbox Breach

Demo script for **Part 4: From Signals to Storyline** of the series
*AI-Ready Data Security: Purview meets Security Copilot*.

Use these prompts in the Security Copilot standalone portal or in the embedded experience in the Microsoft Purview portal.
Replace the placeholders in `<angle brackets>` with values from your demo tenant.

> Security Copilot output depends on the plugins that are enabled, the data your account can see, and what was logged in
> the time window. Run the demo flow once before presenting, and keep screenshots as a fallback.

## Prerequisites

- Security Copilot is available in the tenant: included with Microsoft 365 E5/E7, or provisioned Security Compute Units (SCUs).
- The **Microsoft Purview** plugin is enabled, and Microsoft 365 data sharing with Security Copilot is turned on.
- Your account has the Purview roles needed to read DLP, Insider Risk Management and activity explorer data.
- The demo events from `scripts/` and `policies/` have happened at least 24 hours earlier, so they are visible in reports.

## 1. Initial risk summary

```text
Summarize the main data security risks related to the SharePoint site <AI Playground site URL> in the last 14 days.
Include sensitive files, sharing and permission issues, DLP matches and any AI-related activity.
```

## 2. Timeline reconstruction

```text
Show a timeline of user activity involving sensitive files from <AI Playground site URL> and AI-related DLP events
for <user UPN> in the last 14 days. Order the events by time and include the file name, the action and the policy result.
```

## 3. DLP event summary

```text
Summarize the DLP alerts from the last 14 days where sensitive content was pasted or uploaded to a generative AI site.
Group them by user, AI app and sensitive information type, and tell me which alerts need attention first.
```

## 4. Exposed secret assessment

```text
Identify files in <AI Playground site URL> that match credential sensitive information types, such as the
All credentials bundle. Who accessed or shared these files in the last 14 days?
```

## 5. Intent assessment

```text
Based on the activity above, assess whether this looks like malicious exfiltration or unmanaged AI experimentation.
Explain which signals support each interpretation, and what additional evidence would change the assessment.
```

## 6. Remediation plan

```text
Create a prioritized remediation plan for the AI Playground site: access restrictions, sensitivity labeling,
secret removal and key rotation, DLP for AI interactions, and user coaching.
Mark which steps should be done today and which within 30 days.
```

## 7. User coaching message

```text
Draft a short, non-blaming message to <user display name> explaining why the paste into an external AI tool was blocked,
which approved AI tools they can use instead, and what data must not be used in prompts.
```

## Optional: Security Copilot agents in Purview

If the Purview triage agents are enabled in the tenant, show the **Triage Agent** view on the **Alerts** page of
Data Loss Prevention and Insider Risk Management. Compare the agent's categorization (*Needs attention* / *Less urgent*)
with the manual prompts above.

Documentation:

- [Security Copilot agents in Microsoft Purview](https://learn.microsoft.com/purview/copilot-in-purview-agents-overview)
- [Security Copilot for Microsoft 365 E5 and E7 customers](https://learn.microsoft.com/copilot/security/security-copilot-inclusion)
