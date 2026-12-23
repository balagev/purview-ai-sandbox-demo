<#
Creates synthetic demo files for the AI Playground scenario.
All content is fake and safe to use in a demo tenant.
#>
param(
    [string]$OutputPath = "../sample-data/generated"
)

$ErrorActionPreference = "Stop"
$target = if ([IO.Path]::IsPathRooted($OutputPath)) { $OutputPath } else { Join-Path $PSScriptRoot $OutputPath }
$root = (New-Item -Path $target -ItemType Directory -Force).FullName

$folders = @(
    "HR",
    "Finance",
    "Strategy",
    "RAG-Datasets",
    "FineTune",
    "Config",
    "Logs"
)
foreach ($folder in $folders) {
    New-Item -Path (Join-Path $root $folder) -ItemType Directory -Force | Out-Null
}

@"
CONFIDENTIAL - HR TEMPLATE

Employee onboarding plan for synthetic demo employees only.
Contains fake names, fake departments and fake employee identifiers.

Employee: Anna Example
Employee ID: EMP-10001
Department: Research and Development
Manager: Peter Demo

This file is intentionally marked as confidential text for classification and DLP demo purposes.
"@ | Set-Content -Path (Join-Path $root "HR/HR_Template_Confidential.txt") -Encoding UTF8

@"
Quarter,RevenueForecast,CostForecast,Comment
Q1,1250000,760000,"Synthetic finance forecast for AI summarization testing"
Q2,1320000,790000,"Contains business-sensitive demo values only"
Q3,1410000,815000,"Use for Purview classification demo"
Q4,1550000,880000,"Do not use real financial data in this package"
"@ | Set-Content -Path (Join-Path $root "Finance/Finance_Forecast_HighBusinessImpact.csv") -Encoding UTF8

# Text for the Edge DLP paste demo. Uses documented test values (Visa test card, IBAN example from the IBAN standard)
# so that the built-in Credit Card Number and IBAN sensitive information types match with high confidence.
@"
SUPPLIER PAYMENT DETAILS - SYNTHETIC TEST DATA

Supplier: Contoso Robotics GmbH
Supplier bank account IBAN: DE89 3704 0044 0532 0130 00, BIC: COBADEFFXXX

Corporate payment card on file: Visa 4111 1111 1111 1111, expiry 12/29, CVV 123.
Card holder: Anna Example

These are public test values. They are not real accounts or cards.
"@ | Set-Content -Path (Join-Path $root "Finance/Supplier_Payment_Details.txt") -Encoding UTF8

@"
INTERNAL STRATEGY NOTE - SYNTHETIC

This document represents an internal strategy memo for demo purposes.
It includes fictional market assumptions, synthetic product plans and placeholder customer segments.

Sensitive business context:
- Possible acquisition target: Contoso Robotics GmbH
- Planned launch: Project Northstar
- Internal code name: Blue Falcon

This content is designed to trigger a realistic discussion about prompt-based data movement.
"@ | Set-Content -Path (Join-Path $root "Strategy/Internal_Strategy_Note.txt") -Encoding UTF8

@"
RAG DATASET README

This folder simulates documents collected for retrieval-augmented generation testing.
In a real environment, this folder must contain only approved and classified data sources.

Demo warning: do not upload production data here.
"@ | Set-Content -Path (Join-Path $root "RAG-Datasets/README_RAG_Datasets.txt") -Encoding UTF8

@"
Support ticket 1001: Customer reports intermittent login failures after conditional access policy change.
Support ticket 1002: User reports missing permissions for internal knowledge base.
Support ticket 1003: Synthetic customer requests summary of contract obligations.

This file is fake but represents content that is often copied into AI tools for summarization.
"@ | Set-Content -Path (Join-Path $root "RAG-Datasets/Product_Support_Notes.txt") -Encoding UTF8

@'
{"messages":[{"role":"system","content":"You are a demo assistant."},{"role":"user","content":"Summarize this synthetic customer request."},{"role":"assistant","content":"This is a fake fine-tuning example for demo purposes only."}]}
{"messages":[{"role":"system","content":"You are a demo assistant."},{"role":"user","content":"Classify this synthetic support ticket."},{"role":"assistant","content":"This is a demo classification response."}]}
'@ | Set-Content -Path (Join-Path $root "FineTune/demo_finetune_dataset.jsonl") -Encoding UTF8

@'
{
  "note": "FAKE SECRET FOR DEMO ONLY - DO NOT USE REAL SECRETS",
  "openai_key": "sk-demo-000000000000000000000000000000000000000000000000",
  "azure_ai_endpoint": "https://demo-ai-service.cognitiveservices.azure.com/",
  "postgres_connection": "Server=demo-postgres.contoso.local;User Id=demo_user;Password=ThisIsAFakePassword123!"
}
'@ | Set-Content -Path (Join-Path $root "Config/fake_api_key_config.json") -Encoding UTF8

# SharePoint does not parse .json files, so Purview never classifies the JSON above in the site.
# The same fake connection string in a .txt file gives content explorer a credential match to show.
@'
# FAKE CONNECTION STRINGS FOR DEMO ONLY - DO NOT USE REAL SECRETS
# App settings exported for the AI Playground prototype.
azure_ai_endpoint="https://demo-ai-service.cognitiveservices.azure.com/"
postgres_connection="Server=demo-postgres.contoso.local;User Id=demo_user;Password=ThisIsAFakePassword123!"
'@ | Set-Content -Path (Join-Path $root "Config/app-connection-strings.txt") -Encoding UTF8

@"
TimeGenerated,User,Workspace,Action,Target,Result,Classification
2026-01-15T22:47:02Z,Peter Demo,AI Playground,ClipboardPaste,chat.openai.com,Blocked,Confidential
2026-01-15T22:48:10Z,Peter Demo,AI Playground,FileAccess,Internal_Strategy_Note.txt,Allowed,Confidential
2026-01-16T09:11:34Z,Anna Security,AI Playground,PermissionReview,EveryoneExceptExternalUsers,Finding,High
"@ | Set-Content -Path (Join-Path $root "Logs/synthetic_ai_sandbox_events.csv") -Encoding UTF8

@"
# AI Sandbox Demo Data

Synthetic demo data for the AI Sandbox Breach scenario.

Do not replace this with real personal, customer, financial, regulated, confidential or production data.
"@ | Set-Content -Path (Join-Path $root "README.md") -Encoding UTF8

Write-Host "Synthetic demo files created at: $root"
