# Changelog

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
