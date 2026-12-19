# Architecture notes

## Bicep deployment scope

The Azure deployment is intentionally lightweight. It provides:

- Storage Account for sample AI datasets and logs.
- Key Vault for demonstrating correct secret placement.
- Log Analytics for optional synthetic logging.
- Optional Private Endpoint scaffold for secure Azure resource access.

## Microsoft 365 / Purview scope

These areas are configured outside Bicep:

- SharePoint Online site creation.
- Sensitivity label publication.
- DLP policy creation and tuning.
- Edge for Business browser controls.
- Endpoint DLP onboarding.
- Security Copilot connector/plugin readiness.

## Production hardening ideas

For a production-grade AI sandbox pattern, add:

- Dedicated Entra groups for AI developers and AI data owners.
- Access reviews for sandbox workspaces.
- Privileged Identity Management for administrators.
- Managed identities instead of user-owned credentials.
- Key Vault for secrets.
- Approved RAG data onboarding process.
- Automated sensitivity labeling.
- DLP policy lifecycle: audit → warn → block.
- Defender for Cloud Apps controls for SaaS AI usage where applicable.
- Logging to Microsoft Sentinel.
- Change management and exception process.
