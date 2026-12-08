# 11 – App and dashboards

## Pipeline Governance app

A model-driven app in the host, included in the solution.

| Area | Shows |
|---|---|
| **Pipeline Dashboard** | Pipeline requests, deployment pipelines and stages |
| **Pipeline Approvals** | Pending for more than 3 days, all pending, all approvals, failed deployments |
| **Deployment Approvals** | Every approval, rejection and automatic validation result |
| **Pipeline Deployments** | Onboarding requests; set Status = Completed here when a pipeline is ready |

Approval views use the same column order: Pipeline Name, Stage Name, Status, Requester, Requested On, Approver, Approved / Rejected On, Reason. Rejected and failed views show **Responded By** instead of Approver, so automatic rejections are easy to spot.

### View components

Select one approval in any list (or open the record) and select **View components** on the command bar. A pop-up shows, for that deployment:

- solution name, version in Production now → version being deployed, pre-import validation result
- the failure reason, if the deployment failed
- components that are new, updated or removed
- environment variables: value in Production now vs value being deployed
- connection references

The approval form also has a **Components** tab with the same view. The data comes from the pipeline stage run, so viewers need read access to *Deployment Stage Run* in the host (System Administrators have it).

![Dashboard](../images/dashboard.png)

## Power BI report

Optional. See [`powerbi/README.md`](../powerbi/README.md).

## Auditing

Auditing is enabled on *Deployment Approval* and *Pipeline Deployments* (reminder counters excluded). Turn on auditing for the environment as well (step 02), or nothing is recorded.
