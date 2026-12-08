# Changelog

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
