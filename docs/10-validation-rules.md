# 10 – Validation rules

PipelineDeployer checks every deployment before it asks the BU owner to approve. **All checks run every time**, and the maker gets **every** problem in one message, so they can fix everything before deploying again:

```text
Rejected automatically - 2 problems found:
1) Deployment notes are empty. Describe the change and include one change reference, for example {ChangeRef:CHG0012345}.
2) Jane Doe is the BU owner on PLN001-HR-Agent-SND-to-PRD and cannot approve their own deployment. ...
Fix these and deploy again.
```

## The checks

Names in *italics* are filled in from the deployment (environment names, request name, person).

| # | Check | Fails when | Message shown to the maker |
|---|---|---|---|
| 1 | ApprovalPending | The pipeline isn't waiting for approval | This deployment is not waiting for approval (status *n*). Deploy again. |
| 2 | RequestExists | No pipeline request exists for the Sandbox | No pipeline request was found for the source environment *Sandbox*. Ask the Power Platform team to onboard this environment. |
| 3 | TargetMatches | Requests exist for the Sandbox, but none for this stage's target | The pipeline request for *Sandbox* is set up for *other target*, but this stage deploys to *target*. Use the right pipeline, or ask the Power Platform team to fix the request. |
| 4 | SingleRequest | More than one request exists for the same Sandbox and target | *n* pipeline requests exist for *Sandbox* to *target*. Only one is allowed. Ask the Power Platform team to remove the duplicate. |
| 5 | RequestCompleted | The request isn't **Completed** | The pipeline request *name* has status *Pending / In review / Rejected / Error*, not Completed. The Power Platform team must finish setting up the pipeline first. |
| 6 | BuOwnerValid | The request has no BU owner email | The pipeline request *name* has no valid BU owner email (found: …). Ask the Power Platform team to fix the BU owner. |
| 7 | NotSelfApproval | The person deploying is the BU owner | *Person* is the BU owner on *name* and cannot approve their own deployment. Ask another team member to deploy, or ask the Power Platform team to change the BU owner. |
| 8 | NotesPresent | Deployment notes are empty | Deployment notes are empty. Describe the change and include one change reference, for example {ChangeRef:CHG0012345}. |
| 9 | ChangeRefPresent | No `{ChangeRef:…}` in the notes | No change reference was found in the deployment notes. Add one, for example {ChangeRef:CHG0012345}. *(If "changeref" is there but not in braces: "The change reference must be inside curly braces with no space after the colon…")* |
| 10 | SingleChangeRef | More than one change reference | Found *n* change references in the deployment notes. Keep exactly one {ChangeRef:...}. |
| 11 | ChangeRefFormat | The reference is malformed | One of: missing closing `}` · contains a space · has no value after the colon · not in the format {ChangeRef:CHG0012345} |
| 12 | ChangeRefValid | Your external check says the reference isn't valid | Change reference *ref* is not valid: *your message*. The kit checks that it has 4 to 50 characters and at least one number. To look it up as well, connect your ITSM tool (below). |

Format rules for the change reference are in [09 – Deploy and approve](09-deploy-and-approve.md#change-reference-format).

## What happens on a failed check

- The deployment is **rejected** through the service principal connection, with the full message as the reason. The maker sees it in the pipeline run history (**Approval Comments**).
- A row is added to **Deployment Requests** with status *Rejected* and *Responded By = Automated validation*.
- The maker gets a **validation failed** email listing the problems. It contains no links.
- A rejected attempt uses up the solution version. Deploy the next attempt with a higher version.

## What happens if the flow fails or the approval times out

The `Catch` scope rejects the deployment so it does not stay pending, and closes the pending deployment request rows:

| Cause | Reason shown to the maker | Deployment request status |
|---|---|---|
| No response within 29 days (the flow run limit is 30) | Rejected automatically: no approval response was received within 29 days. Please deploy again. | Cancelled |
| Any other flow error | Rejected automatically: the approval flow hit an error. Please contact the Power Platform team. | Error |

## Extending the rules

The checks are a list in **PipelineDeployer › Try › Compose_Checks**. To add a rule, add an entry with the same three fields:

```json
{
  "Check": "MyRule",
  "Failed": "@<expression that is true when the rule fails>",
  "Message": "Short message that tells the maker what to do."
}
```

Failed checks are collected automatically and listed in the message.

To check the change reference against your ITSM tool, replace **Compose_Change_Reference_Check** with a call to ServiceNow, Azure DevOps or similar, and set `IsValid` and `Message` from the response.

Ideas:
- Block deployments when the pre-import check found missing dependencies (`validationresults` on the stage run).
- Run the checks **before export** with a *Pre-export step* (`OnDeploymentRequested`), so a rejected request doesn't use up a version.
