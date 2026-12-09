# 13 – Upgrade

## Importing a newer version

1. Read [CHANGELOG.md](../CHANGELOG.md) for changes that need action.
2. Export your current solution (backup), or note the current version.
3. Import the new zip into the host. Choose **Upgrade** (the default).
4. Existing connections and environment variable values are kept. New connection references or variables are asked for during import. If a connection reference is renamed in a new version (as in 1.0.0.1 and 1.1.0.0), the new name also shows in any other solution that shares it; its connection is not changed.
5. Data in *Deployment Requests* and *Pipeline Requests* is kept. New columns are added; nothing is removed unless the changelog says so.
6. After import, check the flows are still **On**. Turn any flow that is off back on as the kit service account.

## Upgrading from 1.1.0.0 to 1.1.0.1

Import and choose **Upgrade**. No new connections or variables. After import, check **PipelineRequestMover** is **On** (turn it on as the kit service account if not). New requests are numbered from PLN1000; to start at PLN001 instead, run the one-time command in [06 – step 5](06-import-solution.md#5-start-request-numbers-at-pln001-once). Existing requests and pipelines keep their names.

## Upgrading from 1.0.0.x to 1.1.0.0

1. Set up the **kit service account** first ([04a](04a-kit-service-account.md)): licence, host role, owner of the service principal, Member of the SharePoint site.
2. Import the latest 1.1.0.x as an upgrade, signed in as the kit service account. Fill in the four new environment variables: *Platform team approvers*, *Kit service account*, *Delegated deployment SPN client ID*, *Auto-build pipelines* (`no` keeps building by hand).
3. Bind every connection reference to the kit service account's connections (the service principal one stays as is), then turn all flows off and on as that account.
4. Update the SharePoint list: add the Status choices **In review** and **Rejected**, and turn on attachments ([05](05-sharepoint-list.md)).
5. **PipelineCreation** is no longer in the kit (PipelineRequestReview replaces it). If it is still in the host after the upgrade, turn it off and delete it.
6. Send a test request through the list and check it reaches **Completed** ([08](08-onboard-a-team.md)).

## If you customised the kit

- **Managed + your own changes in an unmanaged layer:** your changes stay on top. To take the new version of a component, remove the unmanaged layer (**Solution layers › Remove active customizations**).
- **Unmanaged:** the import overwrites the kit's components with the new versions. Keep your own changes in a separate solution.

## Uninstall

1. Turn off delegated deployment on every stage that uses it (or delete those stages). Otherwise deployments wait for an approval that nothing handles.
2. Turn off the kit's flows.
3. Delete the **Pipeline Governance Kit** solution (managed). This deletes the two tables **and their data**. Export the data first if you need it.
