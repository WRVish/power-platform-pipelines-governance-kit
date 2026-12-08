# 12 – Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Every deployment is rejected with "No completed pipeline request was found…" | No request row with Status = Completed for that source and target, or the IDs in the request are names, not GUIDs | Fix the row in **Pipeline Deployments** ([08](08-onboard-a-team.md)) |
| "You cannot approve your own deployment" | The deployer is the BU owner on the request | Another person deploys, or change **BuOnwer** on the request |
| Deployment stays *Pending approval*, no email | PipelineDeployer is off, or its trigger connection is broken | Check the flow is On and the run history. Turn it on as the service principal connection owner. |
| Approve or reject fails in PipelineDeployer (`UpdateApprovalStatus`) | The connection picked for **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** is a user connection, or the stage uses a different service principal | Recreate the connection with **Connect with service principal** using the stage's client ID |
| "Not an owner of the service principal" when saving the stage | You are owner of the app registration only | Add yourself as owner of the **enterprise application** |
| Approver cannot find the approval | Approvals live in the host environment | Use the link in the approval email |
| Request stays *Pending* in SharePoint | PipelineRequestMover is off, or the environment variables point to the wrong site or list | Check the two environment variables and the flow run history (it checks every 5 minutes) |
| Request goes to *Error* | A request for the same source and target already exists | Update the existing request instead |
| Components pop-up says details are not available | The viewer cannot read *Deployment Stage Run*, or the run has no validation results yet | Give read access, or open it after the pre-import check has run |
| Flow suspended: "flows owned by service principals are not compliant" | A service principal owns a premium flow without a licence | Process licence, licensed flow group, or a designated licensed co-owner |
| Next deployment fails: version must be higher | A rejected deployment already used that version | Increase the solution version and deploy again |
| A flow can't be turned on: "uses connectors … blocked by a data policy" | A data policy (DLP) on the host blocks or separates the kit's connectors | Allow Dataverse, Office 365 Outlook, Approvals and SharePoint in the same group ([06](06-import-solution.md#data-policies-dlp)) |
| Reminder emails arrive at the wrong hour | Schedule time zone | Change the time zone on PipelineApprovalReminder ([06](06-import-solution.md)) |
