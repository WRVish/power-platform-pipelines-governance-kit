# 08 – Onboard a team

Every pipeline starts with a **pipeline request** in the SharePoint list, and every deployment needs one in status **Completed**. PipelineDeployer looks it up by source and target environment to find the approver (the BU owner). Without it, every deployment is rejected.

## Flow of a request

| # | Who | Does | List status |
|---|---|---|---|
| 1 | Requester | Adds an item to the **PipelineDeployments** list: pipeline name, Sandbox ID, Production ID, BU owner, deployment users, optional attachments | Pending |
| 2 | PipelineRequestMover | Copies the item to the **Pipeline Requests** table, gives it the next request number (PLN001, PLN002…) and renames it `PLN001-<Title>`, in the app and in the SharePoint list. It checks the list every 3 minutes. A second request for the same source and target, or an environment ID that isn't valid, is stopped. | Submitted (or Error) |
| 3 | PipelineRequestReview | Sends a review to the **platform team approvers**: an approval with only **Approve** and **Reject**, plus an email. List attachments are added to the approval. | In review |
| 4a | Platform team | **Approve.** With auto-build on, the kit builds everything (below). With auto-build off, build the pipeline and stage by hand first ([07](07-pipeline-and-stage.md)), then approve. | Completed |
| 4b | Platform team | **Reject** with a comment. The requester gets the comment by email (deployment users in copy). | Rejected |
| 5 | PipelineStatusSync | Sends the requester the *pipeline is ready* email | Completed |

> Screenshots are from a working setup. Names, IDs and people are blurred.

## What auto-build does on Approve

When **Pipeline Kit - Auto-build pipelines** is `yes`, approving a request runs these steps as the kit service account:

1. **Identity check.** Confirms the flow runs as the account in *Pipeline Kit - Kit service account*. If not, it stops and nothing is created.
2. **Environment records.** Registers the Sandbox and Production in the host if they aren't registered yet, and waits for validation.
3. **Pipeline.** Reuses a pipeline with the same name that is already linked to the Sandbox; otherwise creates one named after the request, e.g. `PLN001-HR-Agent-SND-to-PRD`.
4. **Stage.** Creates the stage `<pipeline name>-DPLSTG` to Production, with **delegated deployment** as the service principal in *Pipeline Kit - Delegated deployment SPN client ID*.
5. **Sharing.** Shares the pipeline (read) with the **BU owner** and every **deployment user** who is a user in the host. Anyone who isn't is listed as *share by hand* in the request comment.
6. **Completed.** The request comment records what was built and who it was shared with.

If a step fails, the request goes to **Error** and the platform team gets an email with the reason. Fix the cause, then see [12 – Troubleshooting](12-troubleshooting.md#a-request-went-to-error) to finish it.

If a pipeline and stage for the same Sandbox and Production already exist (found by environment, not by name), approving simply marks the request **Completed** and builds nothing. Use this to bring pipelines you already had under the kit.

## The pipeline is ready email

PipelineStatusSync emails the requester when the request is **Completed**. It shows the pipeline name, the source and target environment names, and how to deploy. A highlighted box reminds every reader to **select this pipeline** in the pipeline dropdown on the solution's **Pipelines** page, because a maker who can see more than one pipeline could otherwise deploy to the wrong environment.

## Building by hand (auto-build off)

Build the pipeline and stage in the Deployment Pipeline Configuration app ([07](07-pipeline-and-stage.md)), then **Approve** the request. The kit checks the pipeline exists. If it can't find one, it emails the platform team and sends the approval again.

You can also set a request to **Completed** in the app. Open **Pipeline Requests** (1), open the team's row, set **Status** (2) to **Completed** and **Save**.

![Pipeline request set to Completed](../images/08-request-completed.png)

A few minutes later the list item shows **Completed** (1), and the requester gets the email.

![Request list item showing Completed](../images/08-sharepoint-request.png)

## Rules for a good request

- **BU owner** is the approver. It must be a different person from the makers who deploy; otherwise the self-approval check rejects their deployments.
- **SourceEnviornment** and **TargetEnviornment** hold **environment IDs** (GUIDs), not names.
- One request per source and target pair.

## Changing the approver later

Edit **BuOnwer** on the request row in the Pipeline Governance app (**Pipeline Requests**). The next deployment uses the new value.

## Deployment users

Every deployment user needs, before the request is approved:

- to be a **user in the host** with the **Deployment Pipeline User** role (the kit does not assign roles);
- maker access in the Sandbox.

Then auto-build shares the pipeline with them. People added to the host later must be shared by hand.

## Adding a deployer later

1. Give them **Deployment Pipeline User** in the host (or add them to the team's Entra group).
2. Share the pipeline with them (Deployment Pipeline Configuration app › the pipeline › **Share**).
3. Give them maker access in the Sandbox.
4. Optionally add them to **Deployment users** on the request in the **Pipeline Governance** app, so the record stays complete.

Next: [09 – Deploy and approve](09-deploy-and-approve.md)
