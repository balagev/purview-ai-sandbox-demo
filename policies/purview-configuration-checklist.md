# Microsoft Purview configuration checklist for the demo

## Required before the demo

- Microsoft Purview portal access with appropriate compliance/security roles.
- Sensitivity labels configured and published to the demo user.
- Endpoint DLP onboarding completed if endpoint controls are part of the demo.
- Microsoft Edge for Business on a managed test device if browser-based controls are shown.
- Audit enabled and enough time for activity data to appear.
- Security Copilot access and Purview/Defender/Entra connectors or plugins available in the demo tenant.

## Demo flow

1. Create AI Playground SharePoint site.
2. Upload synthetic demo files.
3. Intentionally configure broad access in a demo-only group.
4. Apply sensitivity labels to selected files.
5. Enable or demonstrate DSPM / data posture findings.
6. Configure DLP policy in audit/test mode first.
7. Attempt paste/upload into an unmanaged AI app from a managed device.
8. Review event in Purview activity/DLP views.
9. Use Security Copilot prompts from this package to summarize the incident.
10. Run remediation script to restrict access.

## Demo safety

- Never use real personal, customer, financial, regulated, confidential, or production data.
- Never use real API keys or tokens.
- Use a dedicated test tenant or isolated pilot scope.
