# Step-by-step walkthrough with screenshots

This folder holds the click-by-click walkthrough for the article series
**AI-Ready Data Security: Purview meets Security Copilot** on [balagev.eu](https://balagev.eu).
Each article shows only the key screens. The full path, including every portal page and the PowerShell
alternative where one exists, is here.

| Article | Walkthrough |
| --- | --- |
| Part 2: The AI Sandbox Breach | [Build the scenario](part-2-build-the-scenario.md) |
| Part 3: Finding the problem | [Discover the risk with DSPM](part-3-find-the-problem.md) |
| Part 4: From signals to storyline | [Investigate with Security Copilot](part-4-investigate.md) |
| Part 5: Responding to AI data risks | [Respond and enforce guardrails](part-5-respond.md) |
| Part 6: Building an AI-ready data security architecture | [Architecture screens](part-6-architecture.md) |

The planned screenshots for every part are listed in [SHOTLIST.md](SHOTLIST.md).

> [!IMPORTANT]
> Run everything in a dedicated test tenant and a test Azure subscription. All data in this kit is synthetic.
> Portal names and menus change often. The screenshots show the portals as they looked when they were taken (see each caption).

## Screenshot conventions

- **File names:** `pN-NN-short-name.png` in `images/part-N/`, for example `images/part-2/p2-03-sharepoint-site-library.png`.
  The ID matches the shot list.
- **Window:** browser window about 1600 × 900, zoom 100%, light theme. Crop to the part of the page that matters.
- **Redact before committing:** tenant and SharePoint names in URLs (`<tenant>.sharepoint.com`), custom domains and the account name in the
  top-right corner, the subscription name and ID, the tenant ID, real email addresses, profile photos and personal names of test users.
  The synthetic file content can stay.
- **Never commit** a screenshot that shows a real secret, a real customer or a production tenant.
- **Captions:** each image in the walkthrough has a one-line caption that names the portal and the month, for example
  *Microsoft Purview portal, January 2027*.

The images used in the blog articles are copies of the same files, converted to WebP.

Screenshots that don't exist yet are kept as HTML comments, so GitHub shows no broken images. After adding images, run
`python tools/walkthrough-images.py` from the repository root to show them (it also hides any that are still missing and updates the Done column in the shot list).
