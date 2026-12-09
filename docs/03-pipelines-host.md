# 03 – Pipelines host

The host stores pipelines, stages, run history and artifacts. This kit is installed here, because the pipeline events it listens to (`OnApprovalStarted`, `OnDeploymentCompleted`) only fire in the host.

## Steps

> Screenshots are from a working setup. Names, IDs and people are blurred.


1. In the Power Platform admin center, open the host environment › **Resources › Dynamics 365 apps › Install app** › **Power Platform Pipelines** › Install. Follow Microsoft's [custom host guide](https://learn.microsoft.com/power-platform/alm/custom-host-pipelines) if your tenant assigns hosts centrally.
2. Wait until the app shows **Installed**.
   - **Already installed?** Make sure it's up to date: the kit needs version **9.2.26111** or later. Select the app › **Update** if one is offered. An older version makes the kit's import fail with *missing dependencies*.
   - Use a **custom host** like this one. The Microsoft-managed *platform host* can't take custom solutions, so the kit can't be installed there.

   ![Power Platform Pipelines installed in the host](../images/03-host-pipelines-app.png)

   **Install app** (1) starts the install. Search the list for *Pipelines*: **Power Platform Pipelines** must show **Installed** (2).
3. In the host, give the platform team the **Deployment Pipeline Administrator** role.
4. The Sandbox and Production are linked to this host when they're registered as environment records: by the kit when it auto-builds a pipeline ([08](08-onboard-a-team.md)), or by you in the **Deployment Pipeline Configuration** app ([07](07-pipeline-and-stage.md)). An environment can belong to only one host.

Microsoft guide: [Set up pipelines](https://learn.microsoft.com/power-platform/alm/set-up-pipelines) · [Custom host](https://learn.microsoft.com/power-platform/alm/custom-host-pipelines)

## Roles in the host

| Role | Give it to |
|---|---|
| Deployment Pipeline Administrator | Platform team, and the service principal (step 04) |
| Deployment Pipeline User | Every maker who deploys (step 08) |
| System Administrator | The kit service account ([04a](04a-kit-service-account.md)) |

Next: [04 – Service principal](04-service-principal.md)
