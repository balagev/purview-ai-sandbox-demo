# Part 6: Architecture screens

Companion to [Building an AI-ready data security architecture](https://balagev.eu/posts/building-an-ai-ready-data-security-architecture/) (Part 6).
Part 6 is a design article, so there is no new configuration. These screens connect the architecture to what you can see in a tenant.
Take them only if the features are available in your demo tenant.

[← Part 5 walkthrough](part-5-respond.md) · [Walkthrough index](README.md)

---

## Identity plane: agent identities

Microsoft Entra admin center → **Agent ID** → **All agent identities**. Each agent has its own identity, sponsor and owner,
so Conditional Access and audit can apply to it.

![Agent identities](images/part-6/p6-01-entra-agent-identities.png)
*Microsoft Entra admin center: agent identities.*

The two inventories don't match. In the test tenant, Entra listed three agent identities (two created by hand, one from a
Microsoft Foundry project), and none of them appeared in Purview AI observability. Purview reads the Agent 365 registry: an
identity created by hand, or a Foundry agent without the Agent 365 integration, is not in it.

## AI control plane: AI observability

Purview portal → **DSPM** → **AI observability** → select an agent to see its sensitive interactions and the policies that govern it.

<!-- pending-screenshot images/part-6/p6-02-ai-observability-policies.png | AI observability for an agent | *Microsoft Purview portal: policies that govern an agent.* -->

## The full loop

The [demo runbook](../demo-runbook.md) and the [architecture notes](../architecture-notes.md) map every stage of the
AI Sandbox Breach to the three planes: data, identity and access, and AI control.
