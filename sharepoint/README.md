# SharePoint request list

| File | Purpose |
|---|---|
| `PipelineDeployments.xml` | PnP provisioning template for the **PipelineDeployments** list |
| `Create-RequestList.ps1` | Applies the template and prints the values for the solution's environment variables |

```powershell
./Create-RequestList.ps1 -SiteUrl https://<tenant>.sharepoint.com/sites/<site> -ClientId <your-pnp-app-id>
```

Column reference and the manual alternative: [docs/05-sharepoint-list.md](../docs/05-sharepoint-list.md).
