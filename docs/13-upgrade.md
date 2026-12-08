# 13 – Upgrade

## Importing a newer version

1. Read [CHANGELOG.md](../CHANGELOG.md) for changes that need action.
2. Export your current solution (backup), or note the current version.
3. Import the new zip into the host. Choose **Upgrade** (the default).
4. Existing connections and environment variable values are kept. New connection references or variables are asked for during import. If a connection reference is renamed in a new version (as in 1.0.0.1), the new name also shows in any other solution that shares it; its connection is not changed.
5. Data in *Deployment Approval* and *Pipeline Deployments* is kept. New columns are added; nothing is removed unless the changelog says so.
6. After import, check the flows are still **On**. Turn PipelineDeployer back on as the service principal connection owner if it was turned off.

## If you customised the kit

- **Managed + your own changes in an unmanaged layer:** your changes stay on top. To take the new version of a component, remove the unmanaged layer (**Solution layers › Remove active customizations**).
- **Unmanaged:** the import overwrites the kit's components with the new versions. Keep your own changes in a separate solution.

## Uninstall

1. Turn off the flows.
2. Delete the **Pipeline Governance Kit** solution (managed). This deletes the two tables **and their data**. Export the data first if you need it.
3. Turn off delegated deployment on the stage, or approvals will wait with no flow to handle them.
