# Setup guide (one page)

Kit version 1.3.0.0 · 30 December 2026 · [Back to the README](../README.md)

Everything needed to install the kit in a new tenant, in order. Do Steps 1 to 4 before the import, because the import asks for values from each of them.

The steps were tested with a clean install of 1.2.0.0 in new environments on 30 December 2026, from the import to a deployment in Production. Version 1.3.0.0 was then tested as an upgrade of that install. The service account and app registration steps were tested the day before. The numbered guides in this folder have more detail on each step. Already using the kit? See [13 – Upgrade](13-upgrade.md).

## Before you start

### Order of work

1. Create the three environments and install the Pipelines app in the host.
2. Create the kit service account.
3. Create the app registration (service principal).
4. Create the SharePoint site and give the service account access.
5. Create the five connections and import the solution.
6. Run the flow that creates the request list, then check that all twelve flows are on.
7. Request a pipeline and run a test deployment.

### People and access

| Who | Licence | Host | Sandbox | Production |
| --- | --- | --- | --- | --- |
| Kit service account | Power Automate Premium, and a mailbox | System Administrator | None | None |
| App registration (service principal) | None | Deployment Pipeline Administrator | None | System Administrator |
| Pipeline Host Admin, who approves pipeline requests | Premium and a mailbox | Deployment Pipeline Administrator, plus read and write on the kit’s two tables | None | None |
| Maker, who deploys | Premium | Deployment Pipeline User | Environment Maker | None |
| Business owner, who approves deployments | A mailbox | None | None | None |

The maker and the business owner must be different people. Makers who create tables or choices also need **System Customizer** in the Sandbox.

The person doing the setup needs Power Platform Administrator, rights to create users and app registrations in Microsoft Entra ID, and ownership of the SharePoint site. Licensing changes, so check the current [Power Platform Licensing Guide](https://go.microsoft.com/fwlink/?linkid=2085130).

### Use a separate browser profile for each account

You will sign in as the admin, the service account, the maker and the approver. With several accounts in one browser, Power Apps can open the wrong tenant. Before each step, check the account and the environment name at the top right.

### Values to write down

Collect these as you go. Keep the client secret in a vault, never in this document.

| Value | Where you get it | Your value |
| --- | --- | --- |
| Sandbox environment ID | Step 1 |  |
| Production environment ID | Step 1 |  |
| Service account email | Step 2 |  |
| Application (client) ID | Step 3 |  |
| Directory (tenant) ID | Step 3 |  |
| Client secret expiry date | Step 3 |  |
| SharePoint site URL | Step 4 |  |
| Pipeline Host Admin emails | Your team |  |

## Step 1: Environments and pipelines host

You need three environments with Dataverse, all in the same region. The Sandbox and Production must not be linked to another pipelines host. Each needs about 1 GB of free Dataverse database capacity.

| Environment | Type | Dataverse | Managed environment |
| --- | --- | --- | --- |
| Sandbox, where makers build | Sandbox | Yes | Yes |
| Production, the target | Production | Yes | Yes |
| Pipelines host, where the kit is installed | Production | Yes | Not required |

### Create the environments

Do this for each of the three:

1. In the [Power Platform admin center](https://admin.powerplatform.microsoft.com), open **Manage › Environments › New**.
2. Enter the name, region and type.
3. Open **Change default settings**. Dataverse and Managed Environment are both off by default.
4. For the Sandbox and Production, turn on **Managed Environment**, which also turns on Dataverse. For the host, turn on **Dataverse**.
5. Select **Next**, then choose a **security group**, or **None**. **Save** stays disabled until you do.
6. Leave **Enable Dynamics 365 apps** at **No**. The Pipelines app installs without it.
7. Select **Save**, wait until the environment is **Ready**, then copy its **environment ID**.

### Install the Pipelines app in the host

1. Open the host › **Resources › Dynamics 365 apps › Install app**. In a narrow window, **Install app** is under the **…** menu.
2. Scroll down the list to **Power Platform Pipelines**, select it, agree to the terms and select **Install**.
3. Wait 10 to 20 minutes, and select **Refresh** until the status is **Installed**.
4. Check that the version is **9.2.26111 or later**. An older version makes the kit import fail with *missing dependencies*.
5. Give the Pipeline Host Admin the **Deployment Pipeline Administrator** role in the host.

Use a custom host, as above. The Microsoft-managed platform host can’t take custom solutions.

### Turn on auditing

In the host and in Production, open **Settings › Audit and logs › Audit settings**, tick **Start Auditing** and select **Save**.

### Check the data policy

The data policy on the host must allow these four connectors in the same group: **Microsoft Dataverse, Office 365 Outlook, Approvals and SharePoint**. Otherwise the flows can’t be turned on.

### Optional: block unmanaged customizations

The kit doesn’t need this setting. In Production, **Settings › Features › Block unmanaged customizations** stops direct changes. It can also stop some features there, such as publishing Copilot Studio agents.

## Step 2: Kit service account

One normal user account owns every kit connection and flow, so nothing depends on a person who may leave.

1. In the Microsoft 365 admin center, open **Users › Active users › Add a user**. Create a member user, not a guest, for example `pipeline-kit@contoso.com`.
2. Clear **Require this user to change their password when they first sign in**.
3. Assign the premium licence and a licence that includes a mailbox. The account needs no tenant admin role.
4. In the Power Platform admin center, open the host › **Access › Users › See all › Add user** and add the account. A new account isn’t listed in the environment until you do this.
5. In the role panel, scroll down to **System Administrator**, tick it and select **Save**.
6. Select **Save** again in the confirmation box. The role isn’t assigned until you do.

## Step 3: App registration (service principal)

The pipeline imports into Production as this identity, so makers need no Production access.

### Create it

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), open **App registrations › New registration**.
2. Enter a name, such as `Power Platform Pipelines Deployer`.
3. Keep the single-tenant option, leave **Redirect URI** empty and select **Register**. No API permissions are needed.
4. Copy the **Application (client) ID** and the **Directory (tenant) ID**.
5. Open **Certificates & secrets › New client secret**. Copy the **Value**, not the Secret ID, into your vault straight away, because it’s shown only once. Note the expiry date.

To find the app again, look under **All applications**. It may not appear under **Owned applications**.

### Add the service account as owner in both places

1. **App registrations** › your app › **Owners › Add owners** › the kit service account.
2. On the app’s **Overview**, select the link beside **Managed application in local directory**. This opens the enterprise application. Add the same account under **Owners**.

These are separate lists, and adding an owner to one doesn’t add it to the other. If the second is missing, the kit can’t create the pipeline stage.

### Add it to the environments

| Environment | Security role |
| --- | --- |
| Production | System Administrator |
| Pipelines host | Deployment Pipeline Administrator |

For each environment in the table:

1. Open **Settings › Users + permissions › Application users › New app user**.
2. Select **Add an app** and search by client ID.
3. Choose the business unit. It’s named after the environment’s URL, such as `org1a2b3c4d`, not its display name.
4. Select the pencil beside **Security roles**, scroll to the role, tick it and select **Save**.
5. Select **Save** again in the confirmation box, then **Create**.

If Deployment Pipeline Administrator isn’t in the list, the Pipelines app isn’t installed yet.

## Step 4: SharePoint site

Teams request a pipeline by adding an item to a SharePoint list. The kit creates that list for you in Step 6. For now you only need the site.

1. Create a private SharePoint team site, or use an existing one.
2. Add the kit service account as a **Member** of the site. Do this before you create its SharePoint connection.
3. Copy the site URL, up to the site name only, such as `https://contoso.sharepoint.com/sites/Pipelines`.

## Step 5: Connections and import

Do this whole step **signed in as the kit service account**, in the **pipelines host**. Use [Power Automate](https://make.powerautomate.com) for both parts, and allow its pop-ups in your browser.

### Create five connections

Open **Connections › New connection** and create them in this order. Give the two Dataverse connections clear names, because you choose between them during the import.

| # | Connector | Sign in with | What the kit uses it for |
| --- | --- | --- | --- |
| 1 | Microsoft Dataverse, **green icon** | Service account (OAuth) | Saves requests, builds pipelines and starts flows |
| 2 | Microsoft Dataverse, **green icon** | **Service principal**: set **Authentication Type** to Service Principal, then enter the client ID, client secret and tenant ID | Approves or rejects deployments |
| 3 | Office 365 Outlook | Service account | Sends the emails |
| 4 | SharePoint | Service account | Reads and updates the request list |
| 5 | Standard approvals | Service account | Sends the approvals |

The search shows two connectors called Microsoft Dataverse. The grey one is older and doesn’t work with the kit. Check that all five show **Connected**.

### Import the solution

1. Download `PipelineGovernanceKit_1_3_0_0_managed.zip` from the `solution` folder of the [GitHub repository](https://github.com/WRVish/power-platform-pipelines-governance-kit). Use the unmanaged zip only if you want to change the kit.
2. In Power Automate, check that the environment is the **host**. Open **Solutions › Import solution** and select the zip.
3. On the connections page, compare **every row** with the table below. The wizard can preselect the service principal for all three Dataverse rows. A green tick means the connection works, not that it’s the right one. To see or change the connection, open the **…** menu on the row.
4. Fill in the environment variables, then select **Import**. It takes about 5 minutes.

| Name shown during import | Connection to choose |
| --- | --- |
| Pipeline Kit - Dataverse (kit service account) | 1, service account |
| Pipeline Kit - Dataverse (kit service account, deployer trigger) | 1, service account |
| **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** | **2, service principal** |
| Pipeline Kit - Outlook (sending mailbox) | 3 |
| Pipeline Kit - SharePoint (request list) | 4 |
| Pipeline Kit - Approvals (kit service account) | 5 |

| Environment variable | What to enter |
| --- | --- |
| Pipeline Kit - SharePoint site URL | `https://<tenant>.sharepoint.com/sites/<site>`, with nothing after the site name |
| Pipeline Kit - Request list | `PipelineDeployments`. The kit creates a list with this name in Step 6. If you already have the list, its name or ID works |
| Pipeline Kit - Platform team approvers | Pipeline Host Admin emails, separated by `;` |
| Pipeline Kit - Kit service account | The service account’s email |
| Pipeline Kit - Delegated deployment SPN client ID | The Application (client) ID from Step 3 |
| Pipeline Kit - Auto-build pipelines | `yes` to let the kit build pipelines; the default is `no` |
| Pipeline Kit - SPN secret expiry date | Optional. The date the client secret from Step 3 expires, such as `2027-12-31`. The kit emails the Pipeline Host Admin 30 days before. Leave it as `not set` to skip the check |

If you see *one or more flows may not have turned on*, the kit is still installed. That's expected before the request list exists. Step 6 fixes it.

### Change a variable later

Variables are locked inside the kit’s own solution. Open **Solutions › Default Solution › Environment variables**, select the variable and edit **Current Value**. Then turn the flows that use it off and on.

## Step 6: Create the request list and turn on the flows

Do this step still signed in as the kit service account.

Straight after a first import, **PipelineRequestReview or PipelineStatusSync can be off**, because the list they use doesn't exist yet. That's expected. If you try to turn one on too early, you see an error that contains *dynamic operation request* and *List not found*.

**If the host already has pipelines,** turn **PipelineDeployer** off straight after the import. While it's on, it rejects any delegated deployment that has no Completed request in the kit. Add and approve a request for each existing Sandbox and Production pair, then turn it on.

### Create the list

1. Open **Solutions › Pipeline Governance Kit › Cloud flows › PipelineCreateRequestList**. If it's off, turn it on.
2. Select **Run**, then **Run flow**. It takes a few seconds.
3. Check that the run says **Succeeded** in the run history. If it says **Failed**, open the run and read the message in the **Stop with problems** or **Stop wrong list ID** step.
4. Open the site and check that the `PipelineDeployments` list is there.

The flow creates every column with the right name and type, the required settings, the `Status` choices, attachments, version history and the default view. It's safe to run again: it adds columns that are missing and never deletes or changes existing ones. If a column has the wrong type, it tells you and leaves the column alone.

Prefer to create the list yourself? See [05 – SharePoint list](05-sharepoint-list.md#option-b--by-hand).

### Turn on the flows

1. Check that each flow is on. Turn on any that are off, in this order:
   1. PipelineEnvNameSync - Full
   2. PipelineEnvNameSync - Missing Names
   3. PipelineRequestMover
   4. PipelineRequestReview
   5. PipelineStatusSync
   6. PipelineDeploymentCompleted
   7. PipelineApprovalReminder
   8. PipelineReleaseStuckDeployment
   9. PipelineWatchdog
   10. PipelineHealthCheck
   11. PipelineDeployer
2. Run **PipelineHealthCheck** once: open it and select **Run**. If anything is wrong with the connections, the list or the flows, the Pipeline Host Admin gets an email that says what to fix. No email means no problem was found.
3. Open the **Pipeline Governance** app and check that its dashboards load. They're empty at first.

PipelineApprovalReminder and PipelineEnvNameSync - Missing Names use India Standard Time. Change the time zone in each flow’s trigger if you need to.

### Give requesters access

1. On the list, select **Share**, then the people icons at the bottom left of the box to open **Manage access**. Select the **Grant access** icon at the top.
2. Add the person and choose **Can edit items**. The default, **Can edit list**, lets them change the columns.
3. Wait for **Access granted**, then check that the person appears under **Manage access**.

## Step 7: Request a pipeline and test

### Prepare the maker

The kit doesn’t assign roles. In the admin center, give the maker **Deployment Pipeline User** in the host and **Environment Maker** in the Sandbox. Use **Add user** if they aren’t listed, and confirm the second **Save**. Give them no role in Production.

### Request the pipeline

1. The maker adds an item to the request list: pipeline name, both environment IDs, the business owner and the deployment users. They leave **Status** at **Pending**.
2. The kit checks the list every 3 minutes. It adds a number to the name, such as `PLN001`, and the status moves to **Submitted**, then **In review**. Allow about 5 minutes.
3. The Pipeline Host Admin gets two emails and approves from the one with the buttons, or in Approvals.
4. With auto-build on, the kit creates the pipeline and shares it with the maker. With auto-build off, build the pipeline and stage by hand before approving.
5. The item changes to **Completed**, and the maker gets the *pipeline is ready* email.

### Deploy

1. In the Sandbox, the maker opens an unmanaged solution › **Pipelines** and selects the pipeline named in the email.
2. They select **Deploy here › Now › Next** and wait about a minute for the check.
3. They confirm the environment variable values. If the solution has an app, a **Share** page also appears. It can stay blank.
4. On the summary page, they select **Stop generating** if AI notes are being written. They then add one change reference to the notes, such as `{ChangeRef:CHG0012345}`. The reference needs 4 to 50 characters, at least one number and no spaces. The box says it’s optional, but the kit rejects a deployment without one.
5. They select **Deploy**. Packaging takes 1 to 2 minutes, then the stage shows as pending. Select **Refresh** to see the change.
6. The business owner gets two emails: a summary, and the approval with the buttons. They approve.
7. The service principal imports the solution into Production as managed, and the maker gets the *deployed* email.

### Setup is complete when

- [ ] All twelve flows are on and owned by the service account
- [ ] The test request reached **Completed**
- [ ] A deployment without a change reference was rejected automatically
- [ ] A correct deployment was approved and reached Production
- [ ] The deployment and its result appear in the Pipeline Governance app

Source and target environment names can stay blank in the app for up to an hour. Run **PipelineEnvNameSync - Full** to fill them in sooner.

## Common problems

| What you see | Likely cause | Fix |
| --- | --- | --- |
| A flow won’t turn on: *PatchItem is missing required property* | The kit is older than 1.1.0.3 and a list column is required | Upgrade to the latest version ([13 – Upgrade](13-upgrade.md)) |
| A flow won’t turn on, with another error | Data policy, or you’re signed in as someone else | Check the four connectors; sign in as the service account |
| A flow won’t turn on or off: *dynamic operation request … List not found* | The request list doesn’t exist yet, or **Request list** has the wrong name | Run **PipelineCreateRequestList**, then try again. If it still fails, check the site URL, the list name or ID, the SharePoint connection’s account, its site access and the exact column names |
| *Environment could not be found in the tenant* | The browser is using another signed-in account | Use a separate browser profile or a private window |
| Creating a connection does nothing, or a pop-up is blocked | Pop-ups are blocked | Allow pop-ups for `make.powerautomate.com` |
| Power Automate warns about a loop in **PipelineRequestReview** | The flow restarts itself on purpose, for example to resend an approval nobody answered. Each restart waits for a person | Ignore the warning |
| You upgraded, but a flow still shows an old error | Someone edited the flow, and their edit hides the new version | Select the flow › **Solution layers › Remove active customizations** |
| Import fails with *missing dependencies* | The Power Platform Pipelines app is out of date | Update it in the host, then import again |
| **PipelineCreateRequestList** fails with *ListNeedsAttention* | A column exists with the wrong type, or `Status` is missing a choice | Fix or delete the column named in the message, then run the flow again |
| Request stays **Pending** for more than 5 minutes | PipelineRequestMover is off, or a SharePoint variable is wrong | Turn it on and check both variables. The kit then picks the request up by itself |
| Request changes to **Error** | A request for the same Sandbox and Production exists, an environment ID is wrong, or the pipeline couldn’t be built | Read the email the requester got. Correct the cause, then submit a new request |
| Request stays **Submitted** | PipelineRequestReview is off, or no approvers are set | Turn it on; fill in *Platform team approvers* |
| *Only owners of the service principal…* | The service account isn’t an owner | Add it to the enterprise application and the app registration |
| Approve or reject fails | Wrong connection on the SERVICE PRINCIPAL row, or the secret has expired | Choose or recreate the service principal connection |
| Deployment stays pending, or you get an *ACTION NEEDED* email | PipelineDeployer was off, its run was cancelled, or the service principal connection is broken | Follow [Release a stuck deployment](#release-a-stuck-deployment) |
| *2 pipeline requests exist* | Two active requests for the same pair | Set the one you don’t need to **Rejected** in the Pipeline Governance app |
| Version must be higher | A rejected deployment used that version | Increase the solution version and deploy again |
| **New › Table** or **Choice** isn’t available to a maker | Environment Maker can’t create them | Give the maker System Customizer in the Sandbox |

## Release a stuck deployment

**PipelineWatchdog** runs every hour. If a deployment is waiting for an approval that can no longer arrive, it emails the Pipeline Host Admin with the cause and the **stage run ID**. It never approves anything by itself.

1. Fix the cause in the email. For example, turn PipelineDeployer on, or repair the service principal connection.
2. Signed in as the kit service account, open **PipelineReleaseStuckDeployment** and select **Run**.
3. Enter the stage run ID, choose **Approve** or **Reject**, and give a reason.
4. The deployment continues or stops, the maker gets an email, and the reason is saved in the Pipeline Governance app.

Approve only if the business owner has agreed. The flow doesn’t ask them again.

## Keep it running

- **Daily check:** PipelineHealthCheck tests the connections, the list and the flows every day, and emails the Pipeline Host Admin only when something is wrong. It can’t send that email if it is turned off or if the Outlook connection is broken.

- **Client secret:** renew it before it expires, then update the service principal connection. If it expires, no deployment can be approved or rejected.
- **Service account:** after a password or MFA change, sign in as the account and repair its connections.
- **Flow runs:** check the run history every week.

## More help

- [Full documentation and downloads](https://github.com/WRVish/power-platform-pipelines-governance-kit)
- [4-minute video walkthrough](https://youtu.be/GVm8gDkcgVs)
- [Microsoft: custom pipelines host](https://learn.microsoft.com/power-platform/alm/custom-host-pipelines)
- [Microsoft: deploy as a service principal](https://learn.microsoft.com/power-platform/alm/delegated-deployments-setup)
