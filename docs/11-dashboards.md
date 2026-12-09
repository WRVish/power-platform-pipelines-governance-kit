# 11 – App and dashboards

## Pipeline Governance app

A model-driven app in the host, included in the solution.

| Area | Shows |
|---|---|
| **Dashboards** | **Pipeline Approvals**: pending for more than 3 days, all pending, all approvals, failed deployments. **Pipeline Dashboard**: pipeline requests, deployment pipelines and stages |
| **Pipeline Requests** | Onboarding requests from the SharePoint list (table *PipelineDeployments*), with their status (Submitted, In review, Completed, Rejected, Error). If you build pipelines by hand, set Status = Completed here when a pipeline is ready. |
| **Deployment Approvals** | Every approval, rejection and automatic validation result |
| **Pipeline Stage Runs** | The pipeline's own run records |
| **Deployment Environments** | The environments registered in the host |

> Screenshots are from a working setup. Names, IDs and people are blurred.

![Deployment Approvals list](../images/11-all-approvals.png)

**View components** (1) is on the command bar (use it from an open record, see below); **Approval status** (2) shows Approved, Rejected or Error for each deployment.

Approval views use the same column order: Pipeline Name, Stage Name, Status, Requester, Requested On, Approver, Approved / Rejected On, Reason. Rejected and failed views show **Responded By** instead of Approver, so automatic rejections are easy to spot.

### View components

Open an approval (select its name in any list) and select **View components** (1) on the form's command bar. The **Components** tab (2) on the same form shows the same view.

![Deployment approval form](../images/11-approval-form.png)

> On the list itself, View components disappears as soon as you select a row, so use it from the open record.

The pop-up shows, for that deployment:

- solution name, version in Production now → version being deployed, pre-import validation result
- the failure reason, if the deployment failed
- components that are new, updated or removed
- environment variables: value in Production now vs value being deployed
- connection references

The data comes from the pipeline stage run, so viewers need read access to *Deployment Stage Run* in the host (System Administrators have it).

![View components pop-up](../images/11-view-components.png)

The version change (1), the components being deployed (2) and environment variables, Production value vs deployed value (3).

## Auditing

Auditing is enabled on *Deployment Approval* and *Pipeline Deployments* (reminder counters excluded). Turn on auditing for the environment as well (step 02), or nothing is recorded.
