# 04 – Service principal

With **delegated deployment**, the pipeline imports the solution as a service principal instead of the maker. Makers need no rights in Production, and the deployment waits for an approval that this kit handles.

## Steps

> Screenshots are from a working setup. Names, IDs and people are blurred.


1. **Create the app registration** in Microsoft Entra ID (Entra admin center › App registrations › New registration). No redirect URI or API permissions are needed.
2. **Create a client secret or certificate** (Certificates & secrets). Store it in your vault. Note the expiry date and plan rotation.

   ![App registration overview](../images/04-app-registration.png)

   | # | What it is |
   |---|---|
   | 1 | **Application (client) ID**: the SPN Client Id on the stage (07) and in the connection (06) |
   | 2 | **Directory (tenant) ID**: needed for the service principal connection (06) |
   | 3 | **Certificates & secrets**: create the secret here |
   | 4 | **Managed application in local directory**: opens the *enterprise application*, where you add owners in the next step |
3. **Add owners to the enterprise application.** In Entra › **Enterprise applications** (not App registrations) › your app › Owners, add the people who will configure pipeline stages **and the kit service account** ([04a](04a-kit-service-account.md)). Only an owner can turn on delegated deployment, and the kit builds stages as the service account. Add at least two people as well.

   ![Owners of the enterprise application](../images/04-enterprise-app-owners.png)

   Check the page says **Enterprise Application** (1) under the name. Open **Owners** (2) › **Add** (3). Owners of the app registration are a separate list and are not enough.
4. **Create application users** (Power Platform admin center › environment › Settings › Users + permissions › Application users › New app user):

   | Environment | Security role |
   |---|---|
   | Pipelines host | Deployment Pipeline Administrator |
   | Production | System Administrator |

   ![Security roles of the application user in the host](../images/04-app-user-roles.png)

   Select the application user to check its **Security roles** (1). The screenshot is from the host, so it shows **Deployment Pipeline Administrator**.

5. Note the **Application (client) ID**, **Directory (tenant) ID** and the secret. You need them for the service principal connection in step 06 and the stage in step 07.

Microsoft guide: [Deploy pipelines as a service principal](https://learn.microsoft.com/power-platform/alm/delegated-deployments-setup)

## Why the kit needs a service principal connection

When a stage uses delegated deployment, only the service principal (or the configured owner) can approve or reject the deployment. The kit's `PipelineDeployer` flow therefore records the decision through a **Dataverse connection that signs in as the service principal**. You create that connection in step 06.

Next: [04a – Kit service account](04a-kit-service-account.md)
