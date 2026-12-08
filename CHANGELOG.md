# Changelog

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
