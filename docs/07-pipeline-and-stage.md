# 07 – Pipeline and stage

> **Using auto-build?** With *Pipeline Kit - Auto-build pipelines* = `yes`, the kit creates the environment records, pipeline and stage when the platform team approves a request ([08](08-onboard-a-team.md)). Use this guide when auto-build is off, to check what the kit built, or to change a pipeline later.

Pipelines, stages and environment records are **data in the host**, not solution components. You create them in the **Deployment Pipeline Configuration** app in the host, once per team (one pipeline per Sandbox → Production pair).

**Before you start**

- Steps 02–06 are done: Sandbox and Production are managed environments, the Pipelines app is installed in the host, the service principal exists, and the kit is imported.
- You have **Deployment Pipeline Administrator** in the host.
- To turn on delegated deployment, you are an **owner of the enterprise application** in Microsoft Entra ID (step 04).
- You have both **environment IDs** (Power Platform admin center › environment › Environment ID).

> Screenshots are from a working setup. Names, IDs and people are blurred.

**Naming convention (suggested)**

| Record | Pattern | Example |
|---|---|---|
| Environments | The environment's display name | `HR-Sandbox`, `HR-Production` |
| Pipeline | The request's name, including its number | `PLN001-HR-Agent-SND-PRD` |
| Stage | `<pipeline>-DPLSTG` (auto-build uses this) | `PLN001-HR-Agent-SND-PRD-DPLSTG` |

Use the same pipeline name as the team's request, including its number (`PLN001-…`), as shown in the SharePoint list and the Pipeline Governance app ([08](08-onboard-a-team.md)), so the two are easy to match. The kit itself doesn't match by name: it finds a pipeline by its **Sandbox and Production**, so any name works.

## 1. Open the Deployment Pipeline Configuration app

Open the host in Power Apps (**make.powerapps.com** › pick the host environment › **Apps**) and play **Deployment Pipeline Configuration** (1).

![Deployment Pipeline Configuration app in the host](../images/07-1-open-configuration-app.png)

Tip: makers and admins can also reach it from any solution's **Pipelines** page › **Manage pipelines**.

## 2. Register the environments

Do this once for the Sandbox and once for Production.

1. Select **Environments** (1) › **New** (2).

   ![Environments list](../images/07-2-environments-list.png)

2. Fill in the form, then **Save**.

   ![Environment form](../images/07-3-environment-form.png)

   | Field | Sandbox | Production |
   |---|---|---|
   | Name | Display name, e.g. `HR-Sandbox` | e.g. `HR-Production` |
   | Environment Type (1) | **Development Environment** | **Target Environment** |
   | Environment ID (2) | Sandbox environment ID (GUID) | Production environment ID (GUID) |
   | Description | Optional | Optional |

3. Wait until **Validation Status** (3) shows **Success**, and refresh if needed. Both rows must show **Success** on the list (screenshot above, 3) before you continue.

**If Validation Status is not Success**, read **Error Message** on the form:

| Message or symptom | Cause | Fix |
|---|---|---|
| Target must be a managed environment | Production (or Sandbox) isn't a managed environment | Enable Managed Environments ([02](02-environments.md)) |
| Environment is already associated with another host | It is linked to another pipelines host, often the platform host | If it should move to this host, use **Force Link** (4) on the form. Pipelines in the old host can no longer use that environment |
| Access or not found error | Wrong ID, or you aren't an admin of that environment | Copy the ID again from the admin center; check your role |

An environment can belong to only one host. Its type (development or target) can't be changed later. To change it, delete the record and create it again.

## 3. Create the pipeline

1. **Pipelines › New**.
2. Fill in **Pipeline Details** and **Save**.

   ![Pipeline form](../images/07-4-pipeline-form.png)

   | Field | Value |
   |---|---|
   | Name (1) | e.g. `PLN001-HR-Agent-SND-PRD` |
   | Description | Optional: team, business owner |
   | AI deployment notes (2) | **Enabled** lets makers draft deployment notes with AI. They still need to add the `{ChangeRef:…}` line ([09](09-deploy-and-approve.md)) |
   | Allow redeployments of older versions (3) | **Enabled** lets you roll back by redeploying an earlier version from run history. Recommended |

3. After saving, link the Sandbox under **Linked Development Environments** (5). Use **Add Existing Development Environment** (in the subgrid's **⋮** menu if it isn't shown) and pick the Sandbox record from section 2. The subgrid only works after the pipeline is saved ("To enable this content, save the record").

## 4. Create the stage

1. Open the **Deployment stages** tab (4 in the screenshot above) › **New Deployment Stage**.
2. Fill in the target settings.

   ![Stage target settings](../images/07-5-stage-target.png)

   | Field | Value |
   |---|---|
   | Name | e.g. `PLN001-HR-Agent-SND-PRD-DPLSTG` |
   | Deployment Pipeline (1) | This pipeline (filled in for you) |
   | Previous Deployment Stage (2) | **Empty** for a single Sandbox → Production stage. If you add a Test stage later, set Production's previous stage to Test |
   | Target Deployment Environment ID (3) | **Production** |
   | Pre-Export Step Required (4) | **Off** |
   | Pre-Deployment Step Required (5) | **Off** |

   > Leave both pre-steps off. The approval gate comes from delegated deployment, and the kit's PipelineDeployer handles it through `OnApprovalStarted`. Turning on *Pre-Deployment Step Required* adds a second, separate gate that the kit doesn't handle, so deployments stay pending until something else completes that step.

3. Turn on delegated deployment, then **Save**.

   ![Stage delegated deployment settings](../images/07-6-stage-delegated.png)

   | Field | Value |
   |---|---|
   | Is Delegated Deployment (1) | **Ticked** |
   | Delegated Deployment Type (2) | **Service Principal** |
   | SPN Client Id (3) | The **Application (client) ID** from step 04 |
   | Allow sharing requests (4) | Optional, see below |

   Saving fails with *"The deployment stage isn't an owner of the service principal"* if you own only the app registration. Add yourself as owner of the **enterprise application** (step 04).

   **Allow sharing requests.** When it's on, makers can choose security groups that get access to deployed apps, flows or agents. After approval, the service principal shares them automatically. The kit's approval email does **not** list sharing requests. If you turn this on, approvers must check them in the pipeline's run history before approving, or leave it off and share through your normal process.

## 5. Give makers access

1. **Role in the host.** Give each deploying maker the **Deployment Pipeline User** role. The simplest way is **Settings › Security Teams › Deployment Pipeline Users** in this app, or a Microsoft Entra security group mapped to a Dataverse group team. Adding a person then takes one step.
2. **Share the pipeline.** Open the pipeline › **Share › Manage access**. Under **Add user/team** (1), add the makers or their team with **Read**, then **Share** (2).

   ![Share the pipeline](../images/07-7-share-pipeline.png)

3. **Sandbox.** Makers need **Environment Maker** (or a custom role that can create solutions). They need nothing in Production.

## 6. Check it works

Sign in as a maker (or ask one), open the **Sandbox** › **Solutions** › their unmanaged solution › **Pipelines**.

![Pipelines page in the Sandbox](../images/07-8-maker-pipelines.png)

| # | What to check |
|---|---|
| 1 | The pipeline appears in the **Pipeline** list. If it doesn't, check the role and sharing (section 5) |
| 2 | The stage card shows the stage name and Production |
| 3 | After a deployment, the card shows the result. A red banner means the last attempt failed or was rejected. **View details** shows why, including the rejection comment from the kit |
| 4 | **Deploy here** starts a deployment ([09](09-deploy-and-approve.md)) |

Pipelines aren't shown in the Default solution, in managed solutions, or in target environments.

## 7. Fill environment names

Run **PipelineEnvNameSync - Full** once (Power Automate › the flow › **Run**). It copies environment display names onto the kit's rows. After that, the hourly **Missing Names** flow keeps new rows filled.

Microsoft guides: [Custom host pipelines](https://learn.microsoft.com/power-platform/alm/custom-host-pipelines) · [Delegated deployments](https://learn.microsoft.com/power-platform/alm/delegated-deployments-setup) · [Run pipelines](https://learn.microsoft.com/power-platform/alm/run-pipeline)

Next: [08 – Onboard a team](08-onboard-a-team.md)
