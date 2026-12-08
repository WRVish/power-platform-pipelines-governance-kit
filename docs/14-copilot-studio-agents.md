# 14 – Preparing Copilot Studio agents

The kit governs any solution. This page covers what a maker must do so that a **Copilot Studio agent** deploys cleanly from Sandbox to Production through the pipeline.

Full walkthrough with screenshots: [Copilot Studio Agent Deployment: The Proven 2026 Guide](https://www.wrvishnu.com/copilot-studio-agent-deployment/).

## 1. Build the agent in a custom solution

- Create a solution with your own publisher prefix in the Sandbox, and set it as the **preferred solution** in Copilot Studio. New agents and components then land in it.
- For an existing agent: **Add existing › Agent**, then **Add required objects**.
- Don't build in the Default solution. It can't be packaged cleanly.

## 2. Move environment-specific values into environment variables

Anything that differs between Sandbox and Production belongs in an environment variable: SharePoint site URLs, API base URLs, email addresses, list names.

- Credentials go in connection references, or in environment variables of type **Secret** backed by Azure Key Vault.
- Environment variables are read-only inside the agent. After a value changes, republish the agent so it picks up the new value. Secret variables are read at run time.
- During deployment, the pipeline asks for the Production value of each environment variable and connection reference ([09](09-deploy-and-approve.md), step 3).

## 3. Check the agent's harness

What you can make dynamic depends on the harness the agent runs on.

| Capability | Standard harness | Microsoft Copilot harness |
|---|---|---|
| SharePoint or public website knowledge URL from an environment variable | Supported, with the **{x} Insert variable** picker | **Not supported.** The URL is a fixed value |
| Solutions and pipelines | Supported | Supported |

On the Microsoft Copilot harness, the agent still deploys through the pipeline, but the knowledge URL it was built with in the Sandbox goes to Production unchanged. Options:

- Point every environment at the same knowledge source and control access with permissions.
- Change the URL in Production after each deployment, as a checklist step.
- If the agent must switch knowledge URLs per environment and doesn't need skills or memory, use the standard harness.

Harness features change quickly. Check the current [Copilot Studio documentation](https://learn.microsoft.com/microsoft-copilot-studio/) before you design around a gap.

## 4. After deployment: settings that aren't in the solution

These don't travel with the solution. Set them in Production after the first deployment, and check them after later ones:

- Manual authentication settings
- Channels, such as Microsoft Teams and Microsoft 365 Copilot
- Direct Line and web channel security
- Sharing with makers and end users
- Azure Application Insights settings
- Connections bound to connection references

Then **publish** the agent in Production. An imported agent must be published before it can be shared.

## Checklist for the maker

- [ ] Agent and all its components are in one custom solution
- [ ] No hard-coded URLs, emails or IDs; environment variables instead (where the harness allows)
- [ ] Harness checked against section 3
- [ ] Solution version increased since the last deployment attempt
- [ ] Deployment notes contain exactly one `{ChangeRef:…}` ([09](09-deploy-and-approve.md))
- [ ] Post-deployment settings planned (section 4)
