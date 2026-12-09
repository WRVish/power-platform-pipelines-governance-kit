# SharePoint request list

| File | Purpose |
|---|---|
| `PipelineDeployments.xml` | PnP provisioning template for the **PipelineDeployments** list |
| `Create-RequestList.ps1` | Applies the template and prints the values for the solution's environment variables |

```powershell
./Create-RequestList.ps1 -SiteUrl https://<tenant>.sharepoint.com/sites/<site> -ClientId <your-pnp-app-id>
```

Prerequisites (PowerShell 7, PnP app registration) and the full column table for creating the list by hand: [docs/05-sharepoint-list.md](../docs/05-sharepoint-list.md).
