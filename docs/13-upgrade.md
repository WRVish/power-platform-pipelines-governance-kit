# 13 – Upgrade

## Importing a newer version

1. Read [CHANGELOG.md](../CHANGELOG.md) for changes that need action.
2. Export your current solution (backup), or note the current version.
3. Import the new zip into the host. Choose **Upgrade** (the default).
4. Existing connections and environment variable values are kept. New connection references or variables are asked for during import. If a connection reference is renamed in a new version (as in 1.0.0.1 and 1.1.0.0), the new name also shows in any other solution that shares it; its connection is not changed.
5. Data in *Deployment Requests* and *Pipeline Requests* is kept. New columns are added; nothing is removed unless the changelog says so.
6. Check the connection references: **Solutions › Default Solution › Connection references**. **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** must still use the service principal connection. If it changed to the service account's connection, every approve and reject fails, so change it back. During the import, leave **Review and adjust all connections** off: in our tests the reference changed when that switch was used, and stayed correct when it wasn't.
7. After import, check the flows are still **On**. Turn any flow that is off back on as the kit service account.

## Upgrading from 1.2.0.0 to 1.3.0.0

1. **If anyone edited a kit flow**, first remove the edit on each one: select the flow › **Solution layers › Remove active customizations**. Otherwise the old version stays active.
2. Import and choose **Upgrade**, signed in as the kit service account. Leave **Review and adjust all connections** off. The one new variable, *SPN secret expiry date*, is optional.
3. The message *The original workflow definition has been deactivated and replaced* is normal.
4. Check the **SERVICE PRINCIPAL** connection reference (step 6 above).
5. Check that all twelve flows are **On**. The new ones are **PipelineReleaseStuckDeployment**, **PipelineWatchdog** and **PipelineHealthCheck**.
6. Run **PipelineHealthCheck** once. No email means no problem was found.

**What changes for your teams**
- Change references need 4 to 50 characters and at least one number. `{ChangeRef:A1}` is now rejected.
- Requests are picked up every 3 minutes. Any request still *Pending* in the list from before is picked up too, so delete old ones you don't want first.
- Within an hour, the platform team may get an email about deployments that were already stuck.

## Upgrading from 1.1.0.3 to 1.2.0.0

1. Import and choose **Upgrade**, signed in as the kit service account. No new connections or variables.
2. Check the **SERVICE PRINCIPAL** connection reference (step 6 above).
3. Check that all nine flows are **On**. The new one is **PipelineCreateRequestList**.

You don't need to run the new flow if your request list already works. You can run it to check the list: it adds missing columns, and never deletes or changes existing ones.

## Upgrading from 1.1.0.2 to 1.1.0.3

1. Import and choose **Upgrade**, signed in as the kit service account. No new connections or variables.
2. Check the **SERVICE PRINCIPAL** connection reference (step 6 above).
3. Check that all eight flows are **On**.
4. Optional: in the request list, make `Title`, `SourceEnviornment`, `TargetEnviornment`, `BuOnwer` and `DeploymentUsers` required ([05](05-sharepoint-list.md)). Do this only after the upgrade. Lists with optional columns keep working.

## Upgrading from 1.1.0.1 to 1.1.0.2

Import and choose **Upgrade**. No new connections or variables. After import, check **PipelineRequestMover** is **On** (turn it on as the kit service account if not).

Request numbers are now given by the flow instead of a Dataverse autonumber. The next request takes the highest existing number + 1, so numbering simply carries on. If you ran the PowerShell seed command from 1.1.0.1, nothing else is needed.

## Upgrading from 1.1.0.0 to 1.1.0.1

Import and choose **Upgrade**. No new connections or variables. After import, check **PipelineRequestMover** is **On** (turn it on as the kit service account if not). Existing requests and pipelines keep their names. Then upgrade to the latest version (above).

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
