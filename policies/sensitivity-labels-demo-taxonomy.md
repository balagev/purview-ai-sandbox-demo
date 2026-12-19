# Demo sensitivity label taxonomy

Use this only as a demo design. Do not change production labels without a proper information protection design and business approval.

## Labels

| Label | Intended use | Demo behavior |
|---|---|---|
| Public | Non-sensitive content | No DLP block |
| Internal | Normal internal business content | Audit only |
| Confidential | Business-sensitive data | Warn / require justification for unmanaged AI apps |
| Highly Confidential | Regulated or high impact data | Block unmanaged AI app sharing |

## Demo recommendation

For a simple demo, manually label one or two generated files as `Confidential` and one file as `Highly Confidential` from Microsoft 365 apps or the Purview portal. Use those files for the Edge / DLP browser **file upload** test. Copied text carries no label, so the paste test relies on sensitive information types.

Label names differ between tenants (for example `General` instead of `Internal`). Map this taxonomy to the labels that already exist.
