# 09 – Deploy and approve

## Maker: deploy a solution

1. In the Sandbox, open your **unmanaged** solution › **Pipelines**.
2. **Select the correct pipeline** in the pipeline dropdown at the top of the page, the one named in your *pipeline is ready* email. If you can see more than one pipeline, a different one may deploy to a different environment. Then select **Deploy here** on the Production stage.
3. Review the pre-import check (missing dependencies, connections, environment variables) and fill in connection and variable values for Production.
4. In **Deployment notes**, describe the change and include **exactly one** change reference:

   ```text
   {ChangeRef:CHG0012345}

   Summary: Added the leave policy topic and updated the HR API URL.
   Tested in: Sandbox on 02-Dec, signed off by the business owner.
   Rollback: redeploy version 1.0.0.18.
   ```

5. Select **Deploy**. The run shows **Pending approval**.

> Screenshots are from a working setup. Names, IDs and people are blurred.

![Deploy here pane](../images/09-deploy-pane.png)

The first page of **Deploy here**: choose **Now** or **Later** under **Deployment schedule** (1), then **Next** (2). When you select Next, an AI-generated description is created for the solution. Replace or extend it with your notes and the `{ChangeRef:…}` line.

### Change reference format

| Rule | Passes | Rejected |
|---|---|---|
| Curly braces, `ChangeRef:` then the value | `{ChangeRef:CHG0012345}` | `ChangeRef: CHG0012345` |
| Tag is not case-sensitive | `{changeref:CHG0012345}` | – |
| No spaces inside the braces | `{ChangeRef:INC-2026-001}` | `{ChangeRef: CHG0012345}` |
| 4 to 50 characters, with at least one number | `{ChangeRef:CHG0012345}` | `{ChangeRef:A1}`, `{ChangeRef:none}`, `{ChangeRef:}` |
| Only one reference | one tag | two tags |

The value (for example `CHG0012345`) is stored on the approval and the pipeline request. The kit checks the format only; it does not look the reference up in an ITSM tool.

## What happens next

1. **PipelineDeployer** validates the request ([rules](10-validation-rules.md)).
   - **Fails:** the deployment is rejected at once, the requester gets an email with the reason, and the attempt is recorded in the app.
   - **Passes:** the BU owner gets an approval.
2. The **BU owner** receives an email with the solution, versions, change reference, notes and the list of **solution components** and **environment variables**, plus a link to the approval. The same details are in the approval itself.

   ![Approval email](../images/approval-email.png)

3. The BU owner selects **Approve** or **Reject** (with a comment) in the Approvals page or Outlook.
4. Approved: the service principal imports the solution into Production. Rejected: the deployment stops, and the requester gets an email with the comment.
5. When the import finishes, **PipelineDeploymentCompleted** emails the requester the result (succeeded or failed, with the error). After a rejection there is no second email.

Pending approvals get a reminder email every weekday at 09:00, in the time zone set on PipelineApprovalReminder (India Standard Time unless changed, see [06](06-import-solution.md#3-check-the-schedule-time-zone)).

## Check the result as a maker

Open the solution › **Pipelines** › **Run history**. The **Status** column (1) shows each attempt.

![Pipeline run history](../images/09-run-history.png)

Select a run to see its details. **Deployment notes** (1) show what the maker entered; **Approval Comments** (2) show the approver's comment or the kit's reason for an automatic rejection (here: the deployer was also the BU owner).

![Details of a rejected run](../images/09-run-rejected-details.png)

## Good to know

- **A rejected deployment uses up its version.** The solution was already exported with that version, so deploy the next attempt with a higher version.
- **No self-approval.** If the deployer is also the BU owner on the request, the deployment is rejected. Ask another person to deploy or change the BU owner.
- **Makers can cancel** a pending deployment from the pipeline run history. If the BU owner answers afterwards, nothing is deployed and they get a *no action needed* email.
- **One Sandbox, several Productions?** That is allowed. The approval then shows a warning with the other targets, so the BU owner can check that this is the right one.
- **Sharing requests aren't in the approval email.** If the stage has **Allow sharing requests** on, a maker can ask for security groups to get access to deployed apps, flows or agents, and the service principal shares them after approval. Check the request in the pipeline run history before you approve ([07](07-pipeline-and-stage.md#4-create-the-stage)).

Next: [10 – Validation rules](10-validation-rules.md)
