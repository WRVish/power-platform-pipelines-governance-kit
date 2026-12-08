<#
.SYNOPSIS
  Creates the PipelineDeployments request list for the Pipeline Governance Kit.

.DESCRIPTION
  Applies PipelineDeployments.xml (PnP provisioning template) to a SharePoint site
  and prints the site URL and list ID to use as the kit's environment variables.

  Requires PowerShell 7 and PnP.PowerShell. PnP needs an Entra app registration for
  interactive sign-in; create one with Register-PnPEntraIDAppForInteractiveLogin.

.EXAMPLE
  ./Create-RequestList.ps1 -SiteUrl https://contoso.sharepoint.com/sites/PlatformTeam -ClientId 00000000-0000-0000-0000-000000000000
#>
param(
    [Parameter(Mandatory)] [string] $SiteUrl,
    [Parameter(Mandatory)] [string] $ClientId
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Module -ListAvailable -Name PnP.PowerShell)) {
    Install-Module PnP.PowerShell -Scope CurrentUser -Force
}

Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId

$template = Join-Path $PSScriptRoot 'PipelineDeployments.xml'
Invoke-PnPSiteTemplate -Path $template

$list = Get-PnPList -Identity 'Lists/PipelineDeployments'

Write-Host ''
Write-Host 'Request list ready. Use these values when you import the solution:' -ForegroundColor Green
Write-Host "  Pipeline Kit - SharePoint site URL : $SiteUrl"
Write-Host "  Pipeline Kit - Request list       : $($list.Id)"
