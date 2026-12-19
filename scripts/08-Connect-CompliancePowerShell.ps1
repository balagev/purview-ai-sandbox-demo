<#
Connects to Security & Compliance PowerShell for Purview DLP configuration work.
Use this before running policy templates or checking cmdlet syntax.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$AdminUpn
)

$ErrorActionPreference = "Stop"
Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-IPPSSession -UserPrincipalName $AdminUpn

Write-Host "Connected to Security & Compliance PowerShell."
Write-Host "Useful syntax checks:"
Write-Host "  Get-Command New-DlpCompliancePolicy -Syntax"
Write-Host "  Get-Command New-DlpComplianceRule -Syntax"
