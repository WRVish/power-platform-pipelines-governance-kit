# 13 – Upgrade

## Importing a newer version

1. Read [CHANGELOG.md](../CHANGELOG.md) for changes that need action.
2. Export your current solution (backup), or note the current version.
3. Import the new zip into the host. Choose **Upgrade** (the default).
4. Existing connections and environment variable values are kept. New connection references or variables are asked for during import. If a connection reference is renamed in a new version (as in 1.0.0.1 and 1.1.0.0), the new name also shows in any other solution that shares it; its connection is not changed.
5. Data in *Deployment Approval* and *Pipeline Deployments* is kept. New columns are added; nothing is removed unless the changelog says so.
6. After import, check the flows are still **On**. Turn any flow that is off back on as the kit service account.

## Upgrading from 1.0.0.x to 1.1.0.0

1. Set up the **kit service account** first ([04a](04a-kit-service-account.md)): licence, host role, owner of the service principal, Member of the SharePoint site.
2. Import 1.1.0.0 as an upgrade, signed in as the kit service account. Fill in the four new environment variables: *Platform team approvers*, *Kit service account*, *Delegated deployment SPN client ID*, *Auto-build pipelines* (`no` keeps building by hand).
3. Bind every connection reference to the kit service account's connections (the service principal one stays as is), then turn all flows off and on as that account.
4. Update the SharePoint list: add the Status choices **In review** and **Rejected**, and turn on attachments ([05](05-sharepoint-list.md)).
5. **PipelineCreation** is no longer in the kit (PipelineRequestReview replaces it). If it is still in the host after the upgrade, turn it off and delete it.
6. Send a test request through the list and check it reaches **Completed** ([08](08-onboard-a-team.md)).

## If you customised the kit

- **Managed + your own changes in an unmanaged layer:** your changes stay on top. To take the new version of a component, remove the unmanaged layer (**Solution layers › Remove active customizations**).
- **Unmanaged:** the import overwrites the kit's components with the new versions. Keep your own changes in a separate solution.

## Uninstall

1. Turn off the flows.
2. Delete the **Pipeline Governance Kit** solution (managed). This deletes the two tables **and their data**. Export the data first if you need it.
3. Turn off delegated deployment on the stage, or approvals will wait with no flow to handle them.
