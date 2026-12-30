# Changelog

## 1.2.0.0 – 2026-12-30

### Added
- **PipelineCreateRequestList**, a flow that creates the SharePoint request list: every column, the required settings, the Status choices, attachments, versions and the default view. Run it once after the import. Running it again adds what's missing and never deletes or changes existing columns ([05](docs/05-sharepoint-list.md)).

### Changed
- Setup order: import the kit first, then create the list with the flow.
- Troubleshooting: the *List not found* error when a list flow is turned on before the list exists.

### Removed
- The PowerShell script and template for the list. The flow replaces them.

## 1.1.0.3 – 2026-12-30

### Fixed
- **The request list can have required columns again.** PipelineRequestMover, PipelineRequestReview and PipelineStatusSync couldn't be turned on if a list column was required (*PatchItem is missing required property*). They now update only the status, and the title where needed, and leave the other columns alone.

### Changed
- The list script and guide 05 make the request columns required.
- New [one-page setup guide](docs/setup-guide.md), with every step in order.
- Upgrade guide: check the SERVICE PRINCIPAL connection reference after every upgrade ([13](docs/13-upgrade.md)).

## 1.1.0.2 – 2026-12-09

### Changed
- **Request numbers start at PLN001 in every new host, with no extra step.** PipelineRequestMover now gives each request the highest existing number + 1 (PLN001, PLN002… then PLN1000 after PLN999). *Request Number* is a plain text column instead of a Dataverse autonumber, so the PowerShell seed command from 1.1.0.1 is no longer needed and has been removed from the guide.
- PipelineRequestMover handles new requests one at a time, so two requests submitted together can't get the same number.

## 1.1.0.1 – 2026-12-09

### New
- **Request numbers.** Each pipeline request gets the next number (PLN001, PLN002…), and the pipeline is named with it, e.g. `PLN001-HR-Agent-SND-to-PRD`. The number shows in the app, the SharePoint list and every email. Existing requests and pipelines keep their names.

### Changed
- **Deployment Approvals is now Deployment Requests** in the Pipeline Governance app: table, menu, dashboard, views and charts. *Approval Status* is now *Request Status*. Only labels changed; internal names, data and flows are the same.
- The *PipelineDeployments* table is now shown as **Pipeline Requests** everywhere in the app.
- Docs: README has a contents list and a table of every guide; guide 04 has step-by-step application user setup for Production and the host.
- Docs (review): guide 10 rewritten to match the 12 checks PipelineDeployer runs (all failures listed in one message); guide 04 explains the app registration, enterprise application and application user and how to renew the secret; guide 06 has a full environment variable reference; README adds limitations, upkeep, the full prerequisite checklist and a warning for hosts that already have pipelines; troubleshooting and solution README updated.

## 1.1.0.0 – 2026-12-09

**Pipeline requests are now approved by the platform team and built by the kit.**

### New

- **PipelineRequestReview** replaces the PipelineCreation placeholder. Each new request goes to the platform team as an approval with only **Approve** and **Reject** (no reassign, no cancel), plus an email. SharePoint list attachments are added to the approval.
- **Auto-build** (optional, *Pipeline Kit - Auto-build pipelines* = `yes`). On approval, the kit registers the Sandbox and Production if needed, reuses or creates the pipeline, creates a delegated stage `<Title>-DPLSTG`, and shares the pipeline with the BU owner and deployment users. Users who aren't in the host are listed as *share by hand*. With `no`, the platform team builds by hand and the kit checks the pipeline exists before it marks the request Completed.
- **Rejected** requests: the requester gets the comment by email, deployment users in copy, and the list item shows **Rejected**.
- **Pipeline is ready email**: a highlighted *Use the correct pipeline* box for every recipient, the pipeline name in the deploy steps, and environment names next to the IDs.
- **Kit service account** model: one account owns every kit connection and flow. Before building, the kit checks it runs as that account. New guide [04a – Kit service account](docs/04a-kit-service-account.md).
- New environment variables: *Platform team approvers*, *Kit service account*, *Delegated deployment SPN client ID*, *Auto-build pipelines*. No values are included in the zips.

### Changed

- Connection reference display names now say *kit service account* instead of *flow owner*. Logical names are unchanged, so upgrades keep their connections.
- SharePoint list template: attachments on; new Status values **In review** and **Rejected**.
- Pipeline Requests form in the app shows **Deployment users** and **Requester**.
- Docs: README has a *Before you import* checklist and architecture and data flow diagrams; guide 05 gives the PowerShell and by-hand options with the full column table.
- Docs: README reordered (how it works, before you start, setup in order with who signs in); guides 01, 03–09, 11, 12 and 13 updated for request approval, auto-build and the service account.

### Removed

- PipelineCreation (placeholder flow).

**Upgrading from 1.0.0.x:** there are setup steps before and after the import. Follow [13 – Upgrade](docs/13-upgrade.md#upgrading-from-100x-to-1100).

## Docs – 2026-12-08

No change to the solution.

- [07 – Pipeline and stage](docs/07-pipeline-and-stage.md) rewritten with annotated screenshots, field-by-field tables, validation-error fixes and a "check it works" step.
- [09](docs/09-deploy-and-approve.md): note that sharing requests aren't shown in the approval email.
- Screenshots from a working setup (names, IDs and people blurred) added to guides 02, 03, 04, 05, 06, 08, 09 and 11.
- [08](docs/08-onboard-a-team.md) and [11](docs/11-dashboards.md) use the app's real navigation names (**Pipeline Requests**, **Pipeline Stage Runs**, **Deployment Environments**). 08 no longer asks for *Pipeline Created = Yes*, which isn't on the form.
- [09](docs/09-deploy-and-approve.md): how makers check the result and read the rejection reason in run history.
- Known issue: on the Deployment Approvals list, **View components** disappears when a row is selected. Open the record and use the button on the form ([11](docs/11-dashboards.md)).

## 1.0.0.1 – 2026-12-08

No change to flows, tables or the app.

- Connection references have clear names in the import wizard, so you can tell the three Dataverse connections apart. The service principal one is now **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)**. Logical names are unchanged, so upgrading keeps your existing connections.
- Docs: data policy (DLP) check, guide for preparing Copilot Studio agents ([14](docs/14-copilot-studio-agents.md)), link to the full walkthrough.

**Upgrading from 1.0.0.0:** import as an upgrade. If other solutions in your host share these connection references, they will show the new names too. Nothing else changes for them.

## 1.0.0.0 – 2026-12-08

First public release.

- Approval gate for delegated deployments (`OnApprovalStarted`), approved by the BU owner on the pipeline request.
- Validation before approval: notes, one well-formed `{ChangeRef:…}`, completed pipeline request, BU owner email, self-approval block.
- Solution components, versions and environment variables in the approval email and approval card.
- Result email on `OnDeploymentCompleted`; weekday reminders for pending approvals.
- SharePoint onboarding list synced with the Pipeline Deployments table.
- Pipeline Governance model-driven app with dashboards and a View components pop-up.
- Auditing enabled on the kit's tables.
- SharePoint site and list are environment variables; the reminder link uses the flow's own environment.
