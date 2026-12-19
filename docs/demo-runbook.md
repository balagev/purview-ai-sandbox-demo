# Demo runbook: AI Sandbox Breach

## Objective

Show how an unmanaged AI experimentation workspace can become a data security risk, and how Microsoft Purview, DLP, Edge for Business controls, and Security Copilot can help discover, investigate, and remediate the issue.

## Demo stages

### Stage 1: Setup

- Azure resources deployed by Bicep.
- SharePoint AI Playground created.
- Synthetic files uploaded.
- One or more files labeled as Confidential or Highly Confidential.
- Optional broad access added to simulate oversharing.

### Stage 2: Discovery

Show the AI Playground content:

- HR file.
- Finance forecast.
- Strategy note.
- RAG dataset.
- Fine-tuning dataset.
- Fake API key configuration file.

Explain that this is synthetic demo data, but the pattern is realistic.

### Stage 3: Purview posture review

Show or discuss:

- Sensitive data locations.
- Overshared locations.
- Secrets or credentials detection.
- AI app / agent observability if available in the tenant.

### Stage 4: DLP / Edge control

From an Intune-managed Windows test device, sign in to Edge for Business as a pilot user, open
`Finance/Supplier_Payment_Details.txt` in the AI Playground, copy its content and paste it into ChatGPT or Gemini.
Show the block experience, then the event in Activity explorer.

- Paste events are matched by sensitive information types (here *Credit Card Number* and *IBAN*), not by labels.
- Labels apply when a labeled file is uploaded to the AI app.
- Claude isn't a supported app for browser DLP; use ChatGPT, Gemini or DeepSeek.

### Stage 5: Investigation

Use the Security Copilot prompt file:

- Initial risk summary.
- Timeline reconstruction.
- DLP event summary.
- Exposed secret assessment.
- Remediation plan.

### Stage 6: Remediation

Run the remediation script in WhatIf mode first. Then restrict access, remove broad principals, and add the approved AI developer group.

### Stage 7: Wrap-up

Close with the architecture message:

- Data plane: Purview, labels, DLP, DSPM.
- Identity plane: Entra ID, groups, Conditional Access, access reviews.
- AI control plane: approved AI apps, Edge controls, agent observability, Security Copilot.
- SOC loop: discover, investigate, remediate, improve.
