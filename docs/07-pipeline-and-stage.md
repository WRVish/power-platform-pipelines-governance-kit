# 07 – Pipeline and stage

Pipelines, stages and environment records are **data in the host**, not solution components. Create them in the **Deployment Pipeline Configuration** app in the host.

## 1. Register the environments

1. Open **Deployment Pipeline Configuration › Environments › New**.
2. Add the Sandbox: **Environment Type = Development Environment**, paste its **Environment ID**, Save.
3. Add Production: **Environment Type = Target Environment**, paste its ID, Save.
4. Wait until **Validation Status = Success** for both. Refresh the page if needed.

## 2. Create the pipeline

1. **Pipelines › New**. Give it a clear name, e.g. `HR-Agent-SND-PRD`.
2. Optional: **Allow redeployments of older versions** (lets you roll back from run history).
3. Save. In **Linked Development Environments**, add the Sandbox.

## 3. Create the stage

1. In the pipeline, **Deployment Stages › New**.
2. Name it, e.g. `HR-Agent-SND-PRD-STG`, and set **Target Deployment Environment = Production**.
3. Turn on **Is Delegated Deployment**.
   - **Delegated Deployment Type: Service Principal**
   - **Service Principal Client Id:** the app ID from step 04.
   - You must be an owner of the enterprise application to save this.
4. Leave **Pre-Deployment Step Required** and **Pre-Export Step Required** **off**. The approval comes from delegated deployment, and the kit's PipelineDeployer handles it through the `OnApprovalStarted` event.
5. Save.

> Delegated deployment is what adds the approval step. Turning on *Pre-deployment step required* as well adds a second, separate gate that this kit does not handle, and deployments will wait on it.

## 4. Give makers access

1. In the host, give each deploying maker the **Deployment Pipeline User** role. A Microsoft Entra security group mapped to a Dataverse group team keeps this to one step per person.
2. Share the pipeline with them (**Share**, Read).
3. Makers need **Environment Maker** (or a custom role that can create solutions) in the Sandbox. They need nothing in Production.

## 5. Fill environment names

Run **PipelineEnvNameSync - Full** once (Power Automate › the flow › Run). It copies environment display names onto the kit's rows.

Microsoft guide: [Set up pipelines](https://learn.microsoft.com/power-platform/alm/set-up-pipelines)

Next: [08 – Onboard a team](08-onboard-a-team.md)
