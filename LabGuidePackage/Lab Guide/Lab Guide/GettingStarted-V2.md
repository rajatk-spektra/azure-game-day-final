# Getting Started

## Welcome
Welcome to the Azure Game Day challenge for Cloud Operations. In this portal-first lab, you are the on-call operations team responsible for restoring a retail checkout web application that is experiencing degraded performance, failed transactions, and backend dependency issues. Your goal is to investigate the production-like Azure environment, identify the failure chain, and guide the service back to a healthy state by using Azure Portal experiences such as App Service, Application Insights, Azure Monitor, Key Vault, Azure SQL Database, and RBAC.

The environment for this lab is already deployed in an intentionally broken but recoverable state. As you work through the exercises, you will follow a realistic incident flow: triage the outage, correlate telemetry, inspect application configuration, repair an identity access issue, validate the checkout experience, and strengthen operational monitoring.

## Sign in to Azure Portal
1. Open a browser and go to <https://portal.azure.com>.
2. Sign in with the following lab credentials:
   - **Username:** `<inject key="AzureAdUserEmail"></inject>`
   - **Password:** `<inject key="AzureAdUserPassword"></inject>`
3. Confirm that you are working in the correct Azure subscription: `<inject key="SubscriptionID"></inject>`.
4. If prompted, keep the default Microsoft Entra tenant selected: `<inject key="TenantID"></inject>`.

> [!Important]
> Throughout the lab, your deployment-specific resource names include the deployment identifier. When you need to locate the correct environment, use the **<inject key="DeploymentID" enableCopy="false"/>** value shown in your lab instructions and match it to the appropriate resource names in the Azure portal.

## Scenario
Your organization operates a retail checkout application hosted on Azure App Service. Customers are reporting slow checkout responses and intermittent transaction failures during a peak business event. The Cloud Operations team must use the Azure portal to determine what is failing, identify whether the issue is caused by the application, configuration, dependencies, or permissions, and restore service before business impact worsens.

At the start of this Game Day, monitoring is already enabled and the environment includes visible telemetry for investigation. However, the service remains degraded because the application has a broken configuration path and a related identity/RBAC issue that prevents healthy access to required dependent resources.

## Lab Overview
This lab is designed as a guided Azure Game Day for intermediate learners. You will not write code. Instead, you will use Azure Portal experiences to inspect live resource health, review monitoring data, update configuration, verify identity access, and confirm end-to-end application recovery.

The lab environment contains a complete but intentionally degraded retail checkout platform with these major components:
- Azure App Service hosting the checkout web application
- Application Insights for request, failure, dependency, and performance telemetry
- Log Analytics workspace for centralized observability
- Azure SQL Database for order and transaction storage
- Azure Key Vault for application secret or connection reference storage
- Managed identity with RBAC-based access requirements
- Azure Monitor alerting and workbook assets to support portal-first troubleshooting

## Learning Objectives
By the end of this lab, you will be able to:
- Sign in to Azure and identify the correct deployed environment
- Use Application Insights and Azure Monitor to triage a live service incident
- Correlate performance degradation with failed backend dependencies
- Inspect Azure App Service configuration and secret reference patterns
- Verify and remediate managed identity and RBAC access issues
- Confirm recovery of the checkout workflow and healthy service telemetry
- Improve operational readiness with alerting and monitoring updates

## Lab Architecture
The following diagram shows the deployed environment you will investigate during the lab.

```mermaid
flowchart LR
    U[Retail User] --> A[Azure App Service<br/>Checkout Web App]
    A --> AI[Application Insights]
    AI --> LAW[Log Analytics Workspace]
    A --> KV[Azure Key Vault]
    A --> SQL[Azure SQL Database]
    A --> MI[Managed Identity]
    MI --> RBAC[Azure RBAC Role Assignment]
    MON[Azure Monitor Alerts<br/>& Workbook] --> AI
    MON --> LAW
    OPS[Cloud Operations Team<br/>Azure Portal] --> A
    OPS --> MON
    OPS --> KV
    OPS --> SQL
```

## Components Explained
### Azure App Service
Azure App Service hosts the retail checkout application. During the lab, you will review the app's health, configuration, identity settings, and restart behavior from the Azure portal.

### Application Insights
Application Insights collects application telemetry such as request rate, response time, failures, and dependency calls. You will use these views to identify where the checkout flow is breaking and how the incident evolves over time.

### Log Analytics Workspace
The Application Insights resource is workspace-based and connected to a Log Analytics workspace. This gives you a shared location for logs, queries, and monitoring analysis across the environment.

### Azure SQL Database
Azure SQL Database stores the transaction and order data used by the checkout application. A failure in the app's ability to reach SQL is a central part of the scenario you will investigate.

### Azure Key Vault
Azure Key Vault stores secret material or application configuration references required by the checkout app. You will investigate how the app accesses the vault and determine whether permissions are blocking recovery.

### Managed Identity and RBAC
The application uses a managed identity so it can securely access dependent Azure resources without storing credentials directly in code. Part of the incident involves identifying and correcting an access gap in the identity permission path.

### Azure Monitor Alerts and Workbooks
The environment includes preconfigured monitoring assets to help you investigate and later improve operational readiness. In the final exercise, you will review or tune these observability resources to better detect future issues.

## Exercise Roadmap
You will complete the following exercises during the Game Day:

1. **Exercise 1: Triage the checkout outage in Azure Portal**  
   Confirm the incident symptoms and identify degraded response time and failures.

2. **Exercise 2: Correlate telemetry and isolate the SQL dependency problem**  
   Use monitoring data to connect user impact with backend dependency failures.

3. **Exercise 3: Inspect application configuration and secret flow**  
   Review App Service configuration and determine what setting or reference is incorrect.

4. **Exercise 4: Resolve identity and access required for recovery**  
   Verify managed identity configuration and apply the missing RBAC or access fix.

5. **Exercise 5: Restore service health and validate end-to-end checkout flow**  
   Confirm the application can successfully complete checkout transactions again.

6. **Exercise 6: Harden monitoring and operational readiness**  
   Improve alerts, visibility, and operational guardrails for future incidents.

## Prerequisites
Before you begin, make sure that:
- You can sign in to the Azure portal with the provided lab account
- You are comfortable navigating Azure resources through the portal
- You understand basic concepts for App Service, Application Insights, Azure SQL Database, and Key Vault
- You are prepared to complete all tasks without using code or external tooling

## How to Succeed in This Lab
- Stay in the Azure portal unless a step explicitly tells you otherwise.
- Use monitoring signals first before making configuration changes.
- Compare symptoms, dependencies, and permissions before assuming the first visible error is the root cause.
- Watch for relationships between App Service configuration, Key Vault access, and SQL connectivity.
- Use the deployment identifier when locating the correct resources in shared portal views.

> [!Tip]
> If multiple similarly named resources appear in the portal, search using the deployment-specific naming pattern that contains **<inject key="DeploymentID" enableCopy="false"/>**.

## Support Guidance
If a portal blade takes longer than expected to load, refresh the page and verify that you are still in the correct subscription and resource group. Some monitoring views can take a short time to populate. If charts appear empty, widen the time range before continuing.

## Next Step
When you are ready, continue to **Exercise 1** and begin triaging the retail checkout outage from the Azure portal.

## After publishing

> [!Note] These steps run **after** you push the template to CloudLabs — they verify CloudLabs can actually serve this lab guide to candidates.

- **Verify docs-proxy access:** open Templates → your template → **Lab Guide Settings** in <https://admin.cloudlabs.ai> and confirm CloudLabs can reach this repo via the docs proxy. If the repo is private, configure GitHub access at the template level.
- **Verify inline questions and inline validations:** sign in to <https://admin.cloudlabs.ai>, open your template, and walk through one full lab run to confirm every `<question>` and `<validation step="..."/>` renders correctly. Fix any that don't resolve.
