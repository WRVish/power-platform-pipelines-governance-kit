# 10 – Validation rules

PipelineDeployer checks every deployment request before it creates an approval. The checks run in this order; the first one that fails decides the message.

| # | Check | Message shown to the requester |
|---|---|---|
| 1 | The pipeline's approval step is pending | Approval status is not pending (10). |
| 2 | A pipeline request with **Status = Completed** exists for this source and target environment | No completed pipeline request was found for this source and target environment. |
| 3 | Deployment notes are not empty | Deployment notes are required. Please add notes describing the change and deploy again. |
| 4 | Only one change reference | Deployment notes must contain only one change reference. Found *n*. |
| 5 | Change reference is well formed: `{ChangeRef:value}`, no spaces, value not empty | Deployment notes must include a change reference in the format {ChangeRef:XXXXXXXX} (no spaces). |
| 6 | External change reference check | Placeholder that always passes. Replace `Compose_Change_Reference_Check` with a call to your ITSM tool to enforce it. |
| 7 | The request has a BU owner with a valid email | The pipeline request has no valid BU owner email to send the approval to. |
| 8 | **Self-approval:** the person who started the deployment is not a BU owner on the request | You cannot approve your own deployment. Ask another BU owner to deploy, or update the BU owner on the pipeline request. |

## What happens on a failed check

- The deployment is **rejected** through the service principal connection (status 30), with the message as the reason.
- A row is added to **Deployment Approval** with status *Rejected* and *Responded By = Automated validation*.
- The requester gets a **validation failed** email with the reason. It contains no links.

## What happens if the flow fails or the approval times out

The `Catch` scope rejects the deployment so it does not stay pending, and closes the pending approval rows:

| Cause | Reason shown to the maker | Approval row status |
|---|---|---|
| No response within 29 days (the flow run limit is 30) | Rejected automatically: no approval response was received within 29 days. Please deploy again. | Cancelled |
| Any other flow error | Rejected automatically: the approval flow hit an error. Please contact the Power Platform team. | Error |

## Extending the rules

All checks live in one expression: **PipelineDeployer › Try › Compose_Validation › Reason**. Add a new `if(...)` before the final `''` to add a rule. Keep each message short and tell the maker what to do.

Ideas:
- Check the change reference against ServiceNow or Azure DevOps in `Compose_Change_Reference_Check`.
- Block deployments when the pre-import check found missing dependencies (`validationresults` on the stage run).
- Run the checks **before export** with a *Pre-export step* (`OnDeploymentRequested`), so a rejected request does not use up a version.
