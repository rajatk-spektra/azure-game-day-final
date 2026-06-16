# Exercise 01: Triage the Checkout Outage in Azure Portal

### Estimated Duration: 45 Minutes

## Scenario

The retail operations team has escalated a production incident: customers are reporting slow page loads and intermittent checkout failures in the online storefront. As the Cloud Operations responder, your first priority is to confirm the outage symptoms, assess business impact, and gather enough telemetry from Azure Portal to establish what is failing before deeper remediation begins.

## Overview

In this exercise, you will sign in to Azure, verify the degraded checkout experience, inspect the App Service and connected monitoring resources, and use Application Insights and App Service diagnostics to confirm that the incident is real, active, and affecting both performance and transaction reliability.

## Objectives

- Task 1: Sign in and validate the customer impact
- Task 2: Review the App Service health signals
- Task 3: Inspect Application Insights for failure and latency patterns

## Task 1: Sign in and validate the customer impact

In this task, you will access the Azure portal and confirm that the retail checkout application is experiencing visible service degradation.

1. Open a browser and go to [https://portal.azure.com](https://portal.azure.com).
2. Sign in with the following Azure lab credentials:
   - **Username:** `<inject key="AzureAdUserEmail"></inject>`
   - **Password:** `<inject key="AzureAdUserPassword"></inject>`
3. After signing in, confirm that you are working in the correct Azure subscription:
   - **Subscription:** `<inject key="SubscriptionID"></inject>`
   - **Tenant:** `<inject key="TenantID"></inject>`
4. In the Azure portal global search bar, search for **App Services**, and then open the deployed retail checkout web app.
5. Identify the web app associated with your deployment by locating the app name that includes **<inject key="DeploymentID" enableCopy="false"/>** in the resource naming pattern for your environment.
6. On the web app **Overview** page, review the high-level status information and note any signs of degraded behavior such as slow responses, failed requests, or warning indicators.
7. Select the **Default domain** link to open the retail checkout application in a new browser tab.
8. Browse the storefront and attempt a checkout or order submission path that exercises the transaction workflow.
9. Observe the user experience and record what you notice, such as slow page loads, delayed checkout processing, or failed transaction behavior.

> [!Important]
> Do not attempt to fix the issue yet. In this exercise, your goal is to validate the incident and collect evidence that will guide the next investigation steps.

> [!Tip]
> If the application opens successfully but appears slow or inconsistent, repeat the transaction path once or twice so the symptoms are easier to recognize.

## Task 2: Review the App Service health signals

In this task, you will use Azure App Service built-in diagnostics to confirm whether the platform and application show signs of availability or performance problems.

1. Return to the Azure portal and go back to the retail checkout App Service resource.
2. In the left-hand menu, select **Diagnose and solve problems**.
3. On the diagnostics page, review the troubleshooting categories and focus on **Availability and Performance**.
4. Open the relevant diagnostic views, such as **Overview**, **Web App Slow**, or **Web App Down**, if they are available for the app.
5. Review the diagnostic report content for recent problem indicators within the last 24 hours.
6. Note any guidance that points to elevated failures, slow requests, dependency issues, or recent application changes.
7. Return to the App Service **Overview** page and review any charts or quick metrics shown there.
8. From the left menu, open **Metrics** and review request, response time, and error-related signals for the recent incident window.
9. Confirm that the symptoms seen by users align with what App Service monitoring shows in the portal.

> [!Note]
> Azure App Service diagnostics helps you investigate recent availability and performance issues directly from the web app resource in Azure Portal.

## Task 3: Inspect Application Insights for failure and latency patterns

In this task, you will use Application Insights to establish incident scope, identify the affected operation patterns, and confirm that performance and reliability are both degraded.

1. From the App Service resource, open the connected **Application Insights** resource. If an **Application Insights** menu item is available on the web app, use it. Otherwise, open the Application Insights resource from the resource group.
2. On the Application Insights **Overview** page, review the main charts for request rate, failed requests, and server response time.
3. Set the time range to a recent period that captures the active incident, such as the last 30 minutes or 1 hour.
4. In the left menu under **Investigate**, select **Failures**.
5. Review the failure trend to determine whether failed requests are increasing during the incident window.
6. Examine the failed operation table and look for patterns in request names, response codes, exception types, or failing dependency types.
7. Select one failing operation to open more detailed diagnostics and review the end-to-end transaction details.
8. Note the response time, response code, and any dependency-related indicators shown for the selected transaction.
9. Return to the Application Insights investigation experience and review **Performance** or other latency-focused views, if available in the portal experience.
10. Confirm that the incident includes both of the following:
    - Elevated application response time
    - Failed request or failed dependency activity
11. Summarize your findings for the incident record: the service is reachable, but checkout reliability and performance are degraded and require deeper investigation.

<validation step="Confirm monitoring artifacts exist and telemetry signals are available"/>

## Summary

In this exercise, you confirmed the business impact of the checkout incident, validated that the web application is degraded from the user perspective, and used App Service diagnostics plus Application Insights to establish that the problem involves both latency and failures. You are now ready to move from initial triage into telemetry correlation and root-cause isolation in the next exercise.