# 15 – Why pipelines, not manual export and import

Manual export and import works for one maker and one environment. It doesn't scale, and it leaves no control or trace.

| | Manual export and import | Pipelines + this kit |
|---|---|---|
| **Access to Production** | Makers need maker or admin rights in Production | Makers need none. A service principal imports for them. |
| **Approval** | Whatever people agree in chat or email | Business owner approves every deployment, in Power Automate Approvals |
| **Checks before deploy** | Up to the maker | Missing dependencies, connections and variables are checked by the pipeline; notes, change reference and self-approval by the kit |
| **Consistency** | Easy to import unmanaged, the wrong file or the wrong version | The pipeline exports a managed solution from the Sandbox and keeps that exact artifact |
| **History** | Files on someone's laptop | Every run, solution artifact, approver and reason stored in the host |
| **Who can deploy where** | Anyone with access to both environments | Only the people the pipeline is shared with, only to its target |
| **Effort** | Export, download, upload, import, configure, every time | Select **Deploy**, add notes, wait for approval |

Power Platform pipelines give you the deployment engine. **This kit adds the governance around it**: request approval, auto-build, deployment approvals, validation, notifications and reporting.

[Back to the README](../README.md)
