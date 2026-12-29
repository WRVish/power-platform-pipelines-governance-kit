# 02 – Environments

![Environments](../images/environments.png)

| Environment | Type | Managed environment | Purpose | Maker access |
|---|---|---|---|---|
| Development | Sandbox | Yes | Build in an unmanaged solution | Makers |
| Production | Production | Yes | Live solutions, deployed only by the pipeline | Nobody |
| Pipelines host | Production | No | Pipelines, approvals, run history, this kit | Platform team |

## Steps

> Screenshots are from a working setup. Names, IDs and people are blurred.


1. In the [Power Platform admin center](https://admin.powerplatform.microsoft.com), create or pick the three environments: Sandbox, Production and the pipelines host. All need a Dataverse database. For a new environment, open **Change default settings** on the form: Dataverse and Managed Environment are both off by default. You must also choose a security group, or **None**, before you can save. Leave **Enable Dynamics 365 apps** at **No**.
2. Enable **Managed Environments** on the Sandbox and Production (**Manage › Environments › select › Enable Managed Environments**).
   - Optionally turn on **Deployments › Settings › automatically convert pipeline targets to managed environments** for the host. Microsoft blocks deployments to unmanaged targets after a grace period.
3. Optional: on Production, turn on **Block unmanaged customizations** (**Settings › Features**), so the deployed version is the only version. The kit doesn't need it, and it can stop some features there, such as publishing Copilot Studio agents.
4. Turn on auditing in the host and in Production: **Settings › Audit and logs › Audit settings › Start auditing**. The kit's tables already have auditing enabled.
5. Note each environment's **ID** (Environment details page). You need them in steps 07 and 08.

   ![Environment details in the admin center](../images/02-environment-details.png)

   **Environment ID** (1) is on the Details card. **Edit managed environments** (2) is where you turn on Managed Environments.

Need a Test / UAT environment? Add it later as another stage between Sandbox and Production. It must also be a managed environment.

Next: [03 – Pipelines host](03-pipelines-host.md)
