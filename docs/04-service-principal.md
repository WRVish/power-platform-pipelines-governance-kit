# 04 – Service principal

With **delegated deployment**, the pipeline imports the solution as a service principal instead of the maker. Makers need no rights in Production, and the deployment waits for an approval that this kit handles.

## Steps

1. **Create the app registration** in Microsoft Entra ID (Entra admin center › App registrations › New registration). No redirect URI or API permissions are needed.
2. **Create a client secret or certificate** (Certificates & secrets). Store it in your vault. Note the expiry date and plan rotation.
3. **Add owners to the enterprise application.** In Entra › **Enterprise applications** (not App registrations) › your app › Owners, add the people who will configure the pipeline stage. Only an owner of the enterprise application can turn on delegated deployment. Add at least two.
4. **Create application users** (Power Platform admin center › environment › Settings › Users + permissions › Application users › New app user):

   | Environment | Security role |
   |---|---|
   | Pipelines host | Deployment Pipeline Administrator |
   | Production | System Administrator |

5. Note the **Application (client) ID**, **Directory (tenant) ID** and the secret. You need them for the service principal connection in step 06 and the stage in step 07.

Microsoft guide: [Deploy pipelines as a service principal](https://learn.microsoft.com/power-platform/alm/delegated-deployments-setup)

## Why the kit needs a service principal connection

When a stage uses delegated deployment, only the service principal (or the configured owner) can approve or reject the deployment. The kit's `PipelineDeployer` flow therefore records the decision through a **Dataverse connection that signs in as the service principal**. You create that connection in step 06.

Next: [05 – SharePoint list](05-sharepoint-list.md)
