<#
Template for creating a Purview DLP policy concept for AI-related data movement.

Important:
- This is intentionally a template, not a blind deployment script.
- DLP workload/location parameters can vary by tenant, preview state and feature rollout.
- Validate the exact cmdlet syntax in your tenant:
    Get-Command New-DlpCompliancePolicy -Syntax
    Get-Command New-DlpComplianceRule -Syntax
- For Edge for Business AI controls, the portal flow is usually safer for the first implementation.
#>
param(
    [string]$PolicyName = "DEMO - Block Sensitive Data to Unmanaged AI Apps",
    [string]$Mode = "TestWithoutNotifications",
    [string[]]$PilotUsers = @(),
    [string[]]$IncidentReportRecipients = @()
)

$ErrorActionPreference = "Stop"

Write-Host "This script is a guarded template. Review all commands before enabling."
Write-Host "PolicyName: $PolicyName"
Write-Host "Mode: $Mode"

# Example baseline policy for SharePoint/OneDrive content.
# Adjust locations and mode after syntax validation in your tenant.
# New-DlpCompliancePolicy `
#   -Name $PolicyName `
#   -SharePointLocation All `
#   -OneDriveLocation All `
#   -Mode $Mode

# Example rule skeleton. Replace sensitive info types and actions with your real policy design.
# New-DlpComplianceRule `
#   -Name "Block credentials and highly confidential data in AI workflows" `
#   -Policy $PolicyName `
#   -ContentContainsSensitiveInformation @(
#       @{ Name = "All Credentials"; minCount = "1" }
#   ) `
#   -GenerateAlert $true `
#   -NotifyUser $PilotUsers `
#   -GenerateIncidentReport $IncidentReportRecipients

Write-Host "Recommended first step: create the Edge for Business / unmanaged AI app rule in Purview portal, then export/document the final configuration."
