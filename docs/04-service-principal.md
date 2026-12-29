# 04 – Service principal

With **delegated deployment**, the pipeline imports the solution as a service principal instead of the maker. Makers need no rights in Production, and the deployment waits for an approval that this kit handles.

## What you create, and why

A **service principal** is an identity for an application, not a person. The pipeline uses it to import solutions into Production, so no maker needs rights there. In Microsoft Entra ID one service principal shows up in three places. You need all three:

| What | Where | What it is | Why the kit needs it |
|---|---|---|---|
| **App registration** | Entra admin center › App registrations | The application's definition: its **Application (client) ID**, **Directory (tenant) ID** and **client secret** (or certificate) | The client ID goes on every stage and in the kit's environment variable. The secret lets the kit's *SERVICE PRINCIPAL* connection sign in. |
| **Enterprise application** | Entra admin center › Enterprise applications | The service principal itself: the instance of the app in your tenant, created with the app registration | Power Platform checks its **owners**. Only an owner of the enterprise application can turn on delegated deployment on a stage, so the people who build stages **and the kit service account** must be owners. |
| **Application user** | Power Platform admin center › environment › Application users | The service principal as a user in a Dataverse environment, with security roles | In **Production** it imports the solution (System Administrator). In the **host** it records the approve or reject decision (Deployment Pipeline Administrator). |

One service principal can serve all your pipelines. Create one per tenant (or one per business area, if you want to separate them).

## Steps

> Screenshots are from a working setup. Names, IDs and people are blurred.


1. **Create the app registration.** In the [Microsoft Entra admin center](https://entra.microsoft.com) › **Identity › Applications › App registrations › New registration**:
   - **Name:** something clear, e.g. `Power Platform Pipelines Deployer`.
   - **Supported account types:** *Accounts in this organizational directory only* (single tenant).
   - **Redirect URI:** leave empty. No API permissions are needed.

   Select **Register**. Entra creates the matching **enterprise application** (the service principal) at the same time.
2. **Create a client secret or certificate** (Certificates & secrets). Store it in your vault. Note the expiry date and plan rotation.

   ![App registration overview](../images/04-app-registration.png)

   | # | What it is |
   |---|---|
   | 1 | **Application (client) ID**: the SPN Client Id on the stage (07) and in the connection (06) |
   | 2 | **Directory (tenant) ID**: needed for the service principal connection (06) |
   | 3 | **Certificates & secrets**: create the secret here |
   | 4 | **Managed application in local directory**: opens the *enterprise application*, where you add owners in the next step |
3. **Add owners to the enterprise application.** In Entra › **Enterprise applications** (not App registrations) › your app › Owners, add the people who will configure pipeline stages **and the kit service account** ([04a](04a-kit-service-account.md)). Add the same people as owners of the **app registration** (App registrations › your app › Owners) too. Only an owner can turn on delegated deployment, and the kit builds stages as the service account. Add at least two people as well.

   ![Owners of the enterprise application](../images/04-enterprise-app-owners.png)

   Check the page says **Enterprise Application** (1) under the name. Open **Owners** (2) › **Add** (3). Owners of the app registration are a separate list and are not enough.
4. **Add the service principal as an application user** in **Production** and in the **pipelines host**. Without it in Production, every delegated deployment fails at import.

   | Environment | Security role | Why |
   |---|---|---|
   | **Production** (every target environment, including any Test/UAT stage) | **System Administrator** | The service principal imports the solution there |
   | Pipelines host | **Deployment Pipeline Administrator** | It runs the pipeline and records the approval |

   For each environment:

   1. Open the [Power Platform admin center](https://admin.powerplatform.microsoft.com) › **Manage** › **Environments** › select the environment.
   2. Select **Settings** › **Users + permissions** › **Application users**.
   3. Select **+ New app user** › **+ Add an app**, search for the app registration by name or **Application (client) ID**, select it, then **Add**.
   4. **Business unit:** pick the root business unit. It is named after the environment's URL (e.g. `org1a2b3c4d`), not its display name.
   5. **Security roles:** select the pencil, scroll to the role from the table above, tick it, then **Save**, and **Save** again in the confirmation box.
   6. Select **Create**. The app user shows in the list with state **Active**.

   ![Security roles of the application user in the host](../images/04-app-user-roles.png)

   Select the application user to check its **Security roles** (1). The screenshot is from the host, so it shows **Deployment Pipeline Administrator**; in Production it must show **System Administrator**.

5. Note the **Application (client) ID**, **Directory (tenant) ID** and the secret. You need them for the service principal connection in step 06 and the stage in step 07.

## Keep it working: secret expiry

The client secret expires (Entra lets you choose up to 24 months). When it expires, the kit's *Pipeline Kit - Dataverse (SERVICE PRINCIPAL)* connection stops working, and **every approve or reject fails**: deployments stay pending or end in error.

Before it expires:

1. Create a new secret on the app registration (**Certificates & secrets › New client secret**).
2. In the host, signed in as the kit service account, open **Power Automate › Connections**, find the service principal Dataverse connection, and update it with the new secret (or create a new one and select it on the connection reference).
3. Delete the old secret.

Put the expiry date in your team calendar. A certificate instead of a secret works the same way.

Microsoft guide: [Deploy pipelines as a service principal](https://learn.microsoft.com/power-platform/alm/delegated-deployments-setup)

## Why the kit needs a service principal connection

When a stage uses delegated deployment, only the service principal (or the configured owner) can approve or reject the deployment. The kit's `PipelineDeployer` flow therefore records the decision through a **Dataverse connection that signs in as the service principal**. You create that connection in step 06.

Next: [04a – Kit service account](04a-kit-service-account.md)
