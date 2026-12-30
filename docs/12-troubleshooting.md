# 12 – Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Every deployment is rejected with "No pipeline request was found for the source environment…" or "…has status …, not Completed" | No request for that Sandbox and Production, the request isn't **Completed**, or the IDs in the request are names, not GUIDs | Add or fix the request in **Pipeline Requests** ([08](08-onboard-a-team.md)). Messages are listed in [10](10-validation-rules.md) |
| Deployments of a pipeline you had before the kit are all rejected | That Sandbox and Production pair has no Completed request in the kit | Submit a request for the pair and approve it; the kit finds the existing pipeline and marks it Completed ([08](08-onboard-a-team.md#what-auto-build-does-on-approve)) |
| "You cannot approve your own deployment" | The deployer is the BU owner on the request | Another person deploys, or change **BuOnwer** on the request |
| Deployment stays *Pending approval*, no email | PipelineDeployer is off, or its trigger connection is broken | Check the flow is On and the run history. Turn it on signed in as the kit service account. |
| Approve or reject fails in PipelineDeployer (`UpdateApprovalStatus`) | The connection picked for **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** is a user connection, or the stage uses a different service principal | Recreate the connection with **Connect with service principal** using the stage's client ID |
| "Not an owner of the service principal" when saving the stage | You are owner of the app registration only | Add yourself as owner of the **enterprise application** |
| Approver cannot find the approval | Approvals live in the host environment | Use the link in the approval email |
| Request stays *Pending* in SharePoint | It was sent just after PipelineRequestMover was turned on, the flow is off, or the environment variables point to the wrong site or list | Check the two environment variables and the flow run history (it checks every 5 minutes), then submit a new request |
| Request goes to *Error* | A request for the same source and target already exists | Update the existing request instead, or delete the old row in the app if it is no longer needed |
| Components pop-up says details are not available | The viewer cannot read *Deployment Stage Run*, or the run has no validation results yet | Give read access, or open it after the pre-import check has run |
| Flow suspended: "flows owned by service principals are not compliant" | A service principal owns a premium flow without a licence | Process licence, licensed flow group, or a designated licensed co-owner |
| Next deployment fails: version must be higher | A rejected deployment already used that version | Increase the solution version and deploy again |
| A flow can't be turned on: "PatchItem is missing required property" | The kit is older than 1.1.0.3 and a column in the request list is required | Upgrade to 1.1.0.3 ([13](13-upgrade.md)), or set every column to optional, including `Title` |
| A flow can't be turned on or off: *DynamicOperationRequestClientFailure … List not found* | The request list doesn't exist yet, or *Pipeline Kit - Request list* has the wrong name | Run **PipelineCreateRequestList** ([05](05-sharepoint-list.md#option-a--kit-flow)), then try again. If it still fails, check the site URL (nothing after the site name), the list name or ID, the SharePoint connection's account, its access to the site, and the exact column names |
| PipelineCreateRequestList fails with *ListNeedsAttention* | A column has the wrong type, or `Status` is missing a choice | Fix or delete the column named in the **Stop with problems** step, then run the flow again |
| "The environment could not be found in the tenant" | The browser is using another signed-in account | Use a separate browser profile or a private window |
| A flow can't be turned on: "uses connectors … blocked by a data policy" | A data policy (DLP) on the host blocks or separates the kit's connectors | Allow Dataverse, Office 365 Outlook, Approvals and SharePoint in the same group ([06](06-import-solution.md#data-policies-dlp)) |
| Request stays *Submitted*, no review email | PipelineRequestReview is off, or *Platform team approvers* is empty | Turn the flow on as the kit service account; fill in the variable |
| Request goes to *Error*: "The kit Dataverse connection is not running as the kit service account" | PipelineRequestReview's Dataverse connection isn't the account in *Pipeline Kit - Kit service account* | Bind **Pipeline Kit - Dataverse (kit service account)** to that account's connection and turn the flow off and on as that account |
| Auto-build error: "Only owners of the service principal may use it for delegated deployments" | The kit service account isn't an owner of the service principal | Add it as owner of the enterprise application and the app registration ([04a](04a-kit-service-account.md)) |
| Auto-build error on the environment records | The Sandbox or Production is in another host, isn't managed, or the IDs are wrong | Fix the environment, then finish the request (below) |
| Request comment says *share by hand* | That deployment user isn't a user in the host | Add them with **Deployment Pipeline User** and share the pipeline by hand |
| Approved, but the approval comes back with *pipeline not found* | Auto-build is off and the pipeline or stage for that Sandbox and Production doesn't exist yet | Build it ([07](07-pipeline-and-stage.md)), then approve again |
| Can't save or turn on a kit flow: *ConnectionAuthorizationFailed* | You're signed in as someone other than the owner of its connections | Sign in as the kit service account |
| Every approve or reject fails; the service principal connection shows an error | The service principal's client secret expired | Create a new secret and update the connection ([04](04-service-principal.md#keep-it-working-secret-expiry)) |
| All kit flows fail with a connection or sign-in error | The kit service account's password changed, MFA was reset, or the account is disabled | Sign in as the account, open **Power Automate › Connections**, fix each connection marked with an error, then check the flows are On |
| Auto-build is `yes`, but approving sends *pipeline not found* | *Delegated deployment SPN client ID* is empty | Fill it in ([06](06-import-solution.md#environment-variables)), turn PipelineRequestReview off and on, then approve again |
| Reminder emails arrive at the wrong hour | Schedule time zone | Change the time zone on PipelineApprovalReminder ([06](06-import-solution.md)) |

## A request went to Error

Fix the cause first (see the email the platform team received). Then either:

- **Build it by hand.** Create the pipeline and stage ([07](07-pipeline-and-stage.md)). In the **Pipeline Governance** app › **Pipeline Requests**, set the request's **Status** to **Completed**. The team gets the *pipeline is ready* email.
- **Start again.** Delete the request's row in the app, and ask the team to submit a new request in the SharePoint list. Don't just set it to **Rejected**: in 1.2.0.0 and earlier the deployment check still counts the old row and rejects the deployment with *2 pipeline requests exist*.
