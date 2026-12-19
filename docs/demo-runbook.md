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

From a managed test device, attempt to paste labeled sensitive content into an unmanaged AI app. Show the warn/block experience if configured.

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
