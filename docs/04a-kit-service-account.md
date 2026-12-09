# 04a – Kit service account

The kit runs as **one service account**: a normal licensed user account that owns every kit connection and flow. Everything the kit creates (pipelines, stages, emails, approvals) comes from this account, so nothing depends on a person who may leave.

Set it up **before you import the solution**. Most setup problems come from creating connections or turning on flows as the wrong account.

## Why one account

| Reason | Detail |
|---|---|
| Auto-build needs it | Power Platform only lets an **owner of the service principal** create a stage with delegated deployment. The flow that builds pipelines runs on this account's Dataverse connection, so this account must own the service principal. |
| Connections can't be shared | Dataverse connections can't be shared between users. Flows must be turned on by the owner of the connections they use. One account owning all of them keeps this simple. |
| Records have a stable owner | Pipelines and stages built by the kit are owned by the service account, not by whoever approved the request. |

## 1. Create the account

| Item | Requirement |
|---|---|
| Type | A normal user account in Microsoft Entra ID (not a guest), for example `pipeline-kit@contoso.com` |
| Licence | Power Automate Premium (or Power Apps Premium) |
| Mailbox | Yes, if the kit sends email from this account (the Outlook connection). It can be a licensed mailbox or a shared mailbox the account can send as. |
| Sign-in | MFA as your policy requires. Store the credentials in your vault; the platform team signs in with it only for setup and changes. |

## 2. Give it access

| Where | Access | Why |
|---|---|---|
| Pipelines host | **System Administrator** | The flows read and write pipelines, stages, environment records and the kit's tables |
| Microsoft Entra ID | **Owner of the service principal**: add it to the owners of the enterprise application (04, step 3) and of the app registration | Required to create stages with delegated deployment |
| SharePoint site | **Member** (Edit) on the site that holds the request list (05) | Read new requests and update their status |

> Add it in both places: **Enterprise applications › your app › Owners** and **App registrations › your app › Owners**. If it's missing, auto-build fails with *Only owners of the service principal may use it for delegated deployments*.

## 3. Use it for every kit connection and flow

Sign in **as the service account** when you:

| Step | What you do as the service account |
|---|---|
| 06 – Import | Create the connections, import the solution, pick the connections, turn on the flows |
| Later changes | Edit, save, turn off or turn on any kit flow |

| Connection | Sign in as |
|---|---|
| Pipeline Kit - Dataverse (kit service account) | Service account |
| Pipeline Kit - Dataverse (kit service account, deployer trigger) | Service account |
| Pipeline Kit - Approvals (kit service account) | Service account |
| Pipeline Kit - Outlook (sending mailbox) | Service account (or the mailbox it sends as) |
| Pipeline Kit - SharePoint (request list) | Service account |
| **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** | **Connect with service principal** (client ID, secret, tenant ID), created while signed in as the service account |

## 4. Tell the kit which account it is

Set the environment variable **Pipeline Kit - Kit service account** to the account's email (06). Before it builds anything, the kit checks that its Dataverse connection really runs as this account. If it doesn't, the request goes to **Error**, the platform team gets an email, and nothing is created.

## Check

- In the host, **Solutions › Pipeline Governance Kit › Cloud flows**: all flows are **On** and owned by the service account.
- **Connection references**: every reference shows a connection owned by the service account (or the service principal connection).

Next: [05 – SharePoint list](05-sharepoint-list.md)
