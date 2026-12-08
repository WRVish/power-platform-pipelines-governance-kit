# 08 – Onboard a team

Every pipeline needs an approved **pipeline request**. PipelineDeployer looks it up by source and target environment to find the approver. Without a request in status **Completed**, every deployment is rejected.

## Flow of a request

| # | Who | Does | Result |
|---|---|---|---|
| 1 | Requester | Adds an item to the **PipelineDeployments** SharePoint list: pipeline name, Sandbox ID, Production ID, BU owner, deployment users | List status **Pending** |
| 2 | PipelineRequestMover | Copies the item to the **Pipeline Deployments** table (status Pending) | List status **Submitted**, or **Error** if a request for the same source and target already exists |
| 3 | Platform team | Creates or checks the pipeline and stage ([07](07-pipeline-and-stage.md)), gives makers access | – |
| 4 | Platform team | In the **Pipeline Governance** app, opens the request row and sets **Status = Completed** (and **Pipeline Created = Yes**) | – |
| 5 | PipelineStatusSync | Sets the list item to **Completed** and emails the requester | Team can deploy |

## Rules for a good request

- **BU owner** is the approver. It must be a different person from the makers who deploy; otherwise the self-approval check rejects their deployments.
- **SourceEnviornment** and **TargetEnviornment** hold **environment IDs** (GUIDs), not names.
- One request per source and target pair.

## Changing the approver later

Edit **BuOnwer** on the request row in the Pipeline Governance app (Pipeline Deployments). The next deployment uses the new value.

## Adding a deployer later

1. Add the person to the team's Entra group (or give them **Deployment Pipeline User** in the host).
2. Share the pipeline with them.
3. Give them maker access in the Sandbox.

Next: [09 – Deploy and approve](09-deploy-and-approve.md)
