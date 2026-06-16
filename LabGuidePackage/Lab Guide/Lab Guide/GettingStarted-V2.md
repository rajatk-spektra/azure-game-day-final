# Getting Started

## Sign in to Azure

1. Open a browser and go to <https://portal.azure.com>.
2. Sign in with the following credentials:
   - Username: `<inject key="AzureAdUserEmail"></inject>`
   - Password: `<inject key="AzureAdUserPassword"></inject>`
3. Confirm that you are working in subscription `<inject key="SubscriptionID"></inject>` and tenant `<inject key="TenantID"></inject>`.

## Scenario

You are the on-call Cloud Operations engineer for a retail organization running a checkout application on Azure App Service. During an active sales period, the business starts receiving reports that customers cannot complete purchases, pages are loading slowly, and checkout failures are rising. Your job in this Game Day is to investigate the incident by reading the telemetry that was already collected before you arrived, determine the root-cause chain, remediate the broken configuration and access issues, and prove recovery using improved metrics.

At the start of the lab, the environment is intentionally unhealthy. Historical telemetry, alerts, and workbook visuals are already seeded so that you can immediately analyze the incident timeline instead of waiting for data to accumulate.

## Lab Overview

In this lab, you will work through a realistic incident response workflow for a production retail checkout application. You will begin by measuring the business impact, continue into Application Insights and Azure Monitor analysis, validate how application configuration and Key Vault references are behaving, repair managed identity and access problems, restore database-backed checkout functionality, and finally compare before-and-after metrics while improving monitoring coverage.

## Objectives

By the end of this lab, you will be able to:

- Sign in to the Azure environment and identify the deployed resources.
- Interpret pre-ingested request, dependency, failure, latency, and alert telemetry.
- Correlate checkout failures with SQL dependency and Key Vault access problems.
- Inspect application configuration and understand how App Service settings flow into the application.
- Repair managed identity and RBAC issues affecting secret retrieval.
- Validate application recovery using successful transactions and improved monitoring signals.
- Review workbooks and alerts to reduce time-to-detect for future incidents.

## Prerequisites

Before you begin, ensure that you:

- Have access to the Azure portal using the provided lab credentials.
- Understand basic Azure resource navigation in the portal.
- Are comfortable viewing App Service, Application Insights, Azure SQL Database, Key Vault, and Azure Monitor resources.
- Can identify the deployment resources associated with **<inject key="DeploymentID" enableCopy="false"/>**.

> [!Important]
> Throughout the lab, pay close attention to the difference between a symptom and a cause. High response time is a symptom seen by customers. Failed dependencies, secret access failures, and missing permissions are the deeper causes you must validate before fixing the application.

## Architecture

The checkout platform is composed of an App Service front end, observability services, configuration dependencies, and data services. The environment is deployed in a broken state so that learners can practice root-cause analysis against a realistic telemetry trail.

```mermaid
flowchart LR
    U[Retail Customers] --> A[Checkout Web App<br/>Azure App Service]
    A --> AI[Application Insights]
    A --> KV[Azure Key Vault]
    A --> SQL[Azure SQL Database]
    A --> MSI[Managed Identity]
    AI --> LA[Log Analytics Workspace]
    AM[Azure Monitor Alerts] --> Ops[Cloud Operations Engineer]
    WB[Azure Monitor Workbook] --> Ops
    AI --> WB
    LA --> WB
    VM[Lab VM] --> Ops
    Ops --> A
    MSI --> KV
```

### Component explanation

- **Azure App Service** hosts the retail checkout application. This is the user-facing component where customers experience slow page loads and failed checkout submissions.
- **Application Insights** stores application performance telemetry such as requests, dependencies, failures, and response times. You will use it to follow the incident from symptom to cause.
- **Log Analytics workspace** stores monitoring data and supports workbook visuals and historical investigation.
- **Azure SQL Database** stores transaction and order data required for checkout completion.
- **Azure Key Vault** stores secrets that the application must retrieve securely at runtime.
- **Managed Identity** allows the application to authenticate to Azure services without hard-coded credentials.
- **Azure Monitor alerts** show how the incident escalated when latency and failures rose.
- **Workbook visualizations** summarize degraded performance over time so you can compare pre-fix and post-fix behavior.
- **Lab VM** provides an administrator workspace if you need command-line or browser-based validation during the exercises.

## What you should expect to see at the start

When the lab begins, the monitoring data already shows a broken production pattern:

- Request volume exists, proving the application is actively receiving traffic.
- Average response time is elevated above a normal checkout baseline, indicating customers are waiting longer than expected.
- Failed requests and failed dependencies are already visible, which means the issue is not intermittent noise.
- SQL dependency failures appear during checkout operations, suggesting the application is unable to complete database-backed transactions.
- Key Vault access-denied events appear, indicating the application cannot retrieve at least one required secret.
- Alert history and workbook visuals show when the incident started and how it worsened over time.

## Investigation strategy

Use the following workflow during the lab:

1. Start with customer impact and high-level health indicators.
2. Drill into Application Insights requests, failures, dependencies, and performance data.
3. Confirm how application settings and Key Vault references are configured.
4. Inspect managed identity and authorization for secret access.
5. Apply fixes and verify SQL-backed checkout recovery.
6. Compare pre-remediation and post-remediation metrics to prove the incident is resolved.

> [!Tip]
> In real operations work, the fastest route to a fix usually comes from correlation. Do not treat each chart as isolated. A spike in response time, a rise in failed requests, and a matching increase in SQL dependency failures together tell a more reliable story than any single metric by itself.

## Resource identification guidance

As you work through the exercises, identify resources associated with deployment **<inject key="DeploymentID" enableCopy="false"/>**. The deployment ID is included in resource names so that you can distinguish your environment from other lab instances.

Typical resources in scope include:

- Resource group for the Game Day environment
- App Service hosting the checkout site
- Application Insights resource linked to the application
- Log Analytics workspace
- Azure SQL server and database
- Azure Key Vault
- Azure Monitor alert rules and workbook
- Lab VM

![](./media/getting-started-architecture-placeholder.png)

## Lab success criteria

You have successfully completed the lab when you can demonstrate all of the following:

- The checkout application is reachable.
- Telemetry clearly shows the original incident conditions.
- You identified the relationship between customer symptoms, dependency failures, and access problems.
- Managed identity permissions and application configuration are corrected.
- SQL connectivity is restored and checkout succeeds.
- Alerts and workbook views show healthier behavior after remediation.

## After publishing

> [!Note] These steps run **after** you push the template to CloudLabs — they verify CloudLabs can actually serve this lab guide to candidates.

- **Verify docs-proxy access:** open Templates → your template → **Lab Guide Settings** in <https://admin.cloudlabs.ai> and confirm CloudLabs can reach this repo via the docs proxy. If the repo is private, configure GitHub access at the template level.
- **Verify inline questions and inline validations:** sign in to <https://admin.cloudlabs.ai>, open your template, and walk through one full lab run to confirm every `<question>` and `<validation step="..."/>` renders correctly. Fix any that don't resolve.
