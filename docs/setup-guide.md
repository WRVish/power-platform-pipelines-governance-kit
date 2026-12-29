# Setup guide (one page)

Kit version 1.1.0.3 · 30 December 2026 · [Back to the README](../README.md)

Everything needed to install the kit in a new tenant, in order. Import the kit last, because the import asks for values from every earlier step.

The steps come from a fresh install of 1.1.0.2 in a test tenant on 29 December 2026, upgraded to 1.1.0.3 on 30 December. The numbered guides in this folder have more detail on each step. Already using the kit? See [13 – Upgrade](13-upgrade.md).

## Before you start

### Order of work

1. Create the three environments and install the Pipelines app in the host.
2. Create the kit service account.
3. Create the app registration (service principal).
4. Create the SharePoint request list, with its required columns.
5. Create the five connections and import the solution.
6. Check that all eight flows are on.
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
| Request list ID | Step 4 |  |
| Pipeline Host Admin emails | Your team |  |

## Step 1: Environments and pipelines host

You need three environments with Dataverse, all in the same region. Each needs about 1 GB of free Dataverse database capacity.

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
5. On the next page, choose a **security group**, or **None**. **Save** stays disabled until you do.
6. Leave **Enable Dynamics 365 apps** at **No**. The Pipelines app installs without it.
7. Select **Save**, wait until the environment is **Ready**, then copy its **environment ID**.

### Install the Pipelines app in the host

1. Open the host › **Resources › Dynamics 365 apps › Install app**. In a narrow window, **Install app** is under the **…** menu.
2. Scroll to **Power Platform Pipelines**, select it, agree to the terms and select **Install**.
3. Wait about 10 minutes, and select **Refresh** until the status is **Installed**.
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

## Step 4: SharePoint request list

Teams request a pipeline by adding an item to this list.

**Use kit 1.1.0.3 or later with required columns.** In 1.1.0.2 and earlier, a required column stops PipelineRequestMover, PipelineRequestReview and PipelineStatusSync from being turned on.

### Create the site and give access

1. Create a private SharePoint team site, or use an existing one.
2. Add the kit service account as a **Member** of the site. Do this before you create its SharePoint connection.
3. Copy the site URL, up to the site name only, such as `https://contoso.sharepoint.com/sites/Pipelines`.

### Create the list by hand

1. On the site, select **New › List**, choose the plain **List** tile and name it `PipelineDeployments`.
2. Open **List settings › Create column** and add the columns below. Type each name **exactly as shown, including the misspellings**, because the flows use these names. You can change the display name afterwards.
3. Set **Require that this column contains information** as shown in the **Required** column of the table. `Title` starts as optional, so open it and set it to **Yes**.
4. For `Status`, delete the three sample choices before you type yours.
5. Check that attachments are on under **List settings › Advanced settings**. They are by default.
6. Copy the list ID from the address of the List settings page: the GUID after `List=`, between `%7B` and `%7D`.

| Column name | Type | Required | Settings |
| --- | --- | --- | --- |
| `Title` | Single line of text | **Yes** | Already there; holds the pipeline name |
| `SourceEnviornment` | Single line of text | **Yes** | Sandbox environment ID |
| `TargetEnviornment` | Single line of text | **Yes** | Production environment ID |
| `BuOnwer` | Person | **Yes** | One person only; the deployment approver |
| `DeploymentUsers` | Person | **Yes** | Allow multiple; the makers who deploy |
| `Status` | Choice | No | `Pending`, `Submitted`, `In review`, `Completed`, `Rejected`, `Error`; default `Pending` |

### Or create the list with the script

You need PowerShell 7, the PnP.PowerShell module and a PnP app registration. Download the kit’s repository, then run this from its folder:

```
./sharepoint/Create-RequestList.ps1 -SiteUrl https://<tenant>.sharepoint.com/sites/<site> -ClientId <pnp-app-client-id>
```

The script prints the site URL and list ID. Then check in **List settings** that `Title` is required, and set it to **Yes** if it isn’t.

### Give requesters access

1. On the list, select **Share › Manage access › Grant access**.
2. Add the person and choose **Can edit items**. The default, **Can edit list**, lets them change the columns.
3. Wait for **Access granted**, then check that the person appears under **Manage access**.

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

1. Download `PipelineGovernanceKit_1_1_0_3_managed.zip` from the `solution` folder of the [GitHub repository](https://github.com/WRVish/power-platform-pipelines-governance-kit). Use the unmanaged zip only if you want to change the kit.
2. In Power Automate, check that the environment is the **host**. Open **Solutions › Import solution** and select the zip.
3. On the connections page, compare **every row** with the table below. The wizard can preselect the service principal for all three Dataverse rows. A green tick means the connection works, not that it’s the right one.
4. Fill in the six environment variables, then select **Import**. It takes about 3 minutes.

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
| Pipeline Kit - Request list | The list ID from Step 4, or the list name `PipelineDeployments` |
| Pipeline Kit - Platform team approvers | Pipeline Host Admin emails, separated by `;` |
| Pipeline Kit - Kit service account | The service account’s email |
| Pipeline Kit - Delegated deployment SPN client ID | The Application (client) ID from Step 3 |
| Pipeline Kit - Auto-build pipelines | `yes` to let the kit build pipelines; the default is `no` |

If you see *one or more flows may not have turned on*, the kit is still installed. Step 6 shows how to check the flows.

### Change a variable later

Variables are locked inside the kit’s own solution. Open **Solutions › Default Solution › Environment variables**, select the variable and edit **Current Value**. Then turn the flows that use it off and on.

## Step 6: Check the flows

The import can turn some flows on by itself, so check every one.

**If the host already has pipelines,** turn **PipelineDeployer** off straight after the import. While it’s on, it rejects any delegated deployment that has no Completed request in the kit. Add and approve a request for each existing Sandbox and Production pair, then turn it on.

1. Still signed in as the service account, open **Solutions › Pipeline Governance Kit › Cloud flows**.
2. Check that each flow is on. Turn on any that are off, in this order:
   1. PipelineEnvNameSync - Full
   2. PipelineEnvNameSync - Missing Names
   3. PipelineRequestMover
   4. PipelineRequestReview
   5. PipelineStatusSync
   6. PipelineDeploymentCompleted
   7. PipelineApprovalReminder
   8. PipelineDeployer
3. **Wait about 5 minutes** before anyone sends a request. A request sent just after PipelineRequestMover is turned on can be missed, with no error.
4. Open the **Pipeline Governance** app and check that its dashboards load. They’re empty at first.

PipelineApprovalReminder and PipelineEnvNameSync - Missing Names use India Standard Time. Change the time zone in each flow’s trigger if you need to.

## Step 7: Request a pipeline and test

### Prepare the maker

The kit doesn’t assign roles. In the admin center, give the maker **Deployment Pipeline User** in the host and **Environment Maker** in the Sandbox. Use **Add user** if they aren’t listed, and confirm the second **Save**. Give them no role in Production.

### Request the pipeline

1. The maker adds an item to the request list: pipeline name, both environment IDs, the business owner and the deployment users. They leave **Status** at **Pending**.
2. Usually within a minute, the kit adds a number to the name, such as `PLN001`, and the status moves to **In review**. Allow up to 5 minutes.
3. The Pipeline Host Admin approves it from the email or in Approvals.
4. With auto-build on, the kit creates the pipeline and shares it with the maker. With auto-build off, build the pipeline and stage by hand before approving.
5. The item changes to **Completed**, and the maker gets the *pipeline is ready* email.

### Deploy

1. In the Sandbox, the maker opens an unmanaged solution › **Pipelines** and selects the pipeline named in the email.
2. They select **Deploy here › Now › Next** and wait about a minute for the check.
3. They confirm the environment variable values. If the solution has an app, a **Share** page also appears. It can stay blank.
4. On the summary page, they select **Stop generating** if AI notes are being written. They then add one change reference to the notes, such as `{ChangeRef:CHG0012345}`. The box says it’s optional, but the kit rejects a deployment without one.
5. They select **Deploy**. Packaging takes 1 to 2 minutes, then the stage shows as pending. Select **Refresh** to see the change.
6. The business owner gets two emails: a summary, and the approval with the buttons. They approve.
7. The service principal imports the solution into Production as managed, and the maker gets the *deployed* email.

### Setup is complete when

- [ ] All eight flows are on and owned by the service account
- [ ] The test request reached **Completed**
- [ ] A deployment without a change reference was rejected automatically
- [ ] A correct deployment was approved and reached Production
- [ ] The deployment and its result appear in the Pipeline Governance app

Source and target environment names can stay blank in the app for up to an hour. Run **PipelineEnvNameSync - Full** to fill them in sooner.

## Common problems

| What you see | Likely cause | Fix |
| --- | --- | --- |
| A flow won’t turn on: *PatchItem is missing required property* | The kit is older than 1.1.0.3 and a list column is required | Upgrade to 1.1.0.3, or set every column to optional, including Title |
| A flow won’t turn on, with another error | Data policy, or you’re signed in as someone else | Check the four connectors; sign in as the service account |
| An error about *dynamic values*, or the list can’t be found | Power Automate can’t open the list | Check the site URL, the list name or ID, the SharePoint connection’s account, its site access and the exact column names |
| *Environment could not be found in the tenant* | The browser is using another signed-in account | Use a separate browser profile or a private window |
| Creating a connection does nothing, or a pop-up is blocked | Pop-ups are blocked | Allow pop-ups for `make.powerautomate.com` |
| Import fails with *missing dependencies* | The Power Platform Pipelines app is out of date | Update it in the host, then import again |
| Request stays **Pending** | It was sent just after PipelineRequestMover was turned on, the flow is off, or a SharePoint variable is wrong | Check the flow and both variables, then submit a new request |
| Request changes to **Error** | A request for the same Sandbox and Production already exists | Use the existing pipeline |
| Request stays **Submitted** | PipelineRequestReview is off, or no approvers are set | Turn it on; fill in *Platform team approvers* |
| *Only owners of the service principal…* | The service account isn’t an owner | Add it to the enterprise application and the app registration |
| Approve or reject fails | Wrong connection on the SERVICE PRINCIPAL row, or the secret has expired | Choose or recreate the service principal connection |
| Deployment stays pending with no email | PipelineDeployer is off | Turn it on and check its trigger connection |
| *2 pipeline requests exist* | An old rejected request for the same pair is still there | Delete the old row in the Pipeline Governance app |
| Version must be higher | A rejected deployment used that version | Increase the solution version and deploy again |
| **New › Table** or **Choice** isn’t available to a maker | Environment Maker can’t create them | Give the maker System Customizer in the Sandbox |

## Keep it running

- **Client secret:** renew it before it expires, then update the service principal connection. If it expires, no deployment can be approved or rejected.
- **Service account:** after a password or MFA change, sign in as the account and repair its connections.
- **Flow runs:** check the run history every week.

## More help

- [Full documentation and downloads](https://github.com/WRVish/power-platform-pipelines-governance-kit)
- [4-minute video walkthrough](https://youtu.be/GVm8gDkcgVs)
- [Microsoft: custom pipelines host](https://learn.microsoft.com/power-platform/alm/custom-host-pipelines)
- [Microsoft: deploy as a service principal](https://learn.microsoft.com/power-platform/alm/delegated-deployments-setup)
