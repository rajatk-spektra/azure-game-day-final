# Exercise 02: Correlate telemetry and isolate the SQL dependency problem

### Estimated Duration: 45 Minutes

## Scenario

The incident bridge is now focused on the checkout transaction path. Initial triage showed that the retail checkout application is responding slowly and some customer purchases are failing. Your next job as the Cloud Operations team is to use Azure Monitor and Application Insights to move from symptom to suspected root cause. You need to prove whether the degraded user experience is tied to a backend dependency and determine if Azure SQL is the most likely failing component.

## Overview

In this exercise, you will use the Azure portal to review Application Insights failure and performance data, drill into end-to-end transaction details, and correlate those findings with Azure SQL monitoring signals. By the end of the exercise, you will have isolated the failing dependency path to the SQL backend and gathered enough evidence to continue remediation in later exercises.

## Objectives

- Task 1: Sign in and open the incident resources
- Task 2: Investigate failed requests and dependency trends in Application Insights
- Task 3: Correlate the failure pattern with Azure SQL monitoring data
- Task 4: Record the operational conclusion and prepare for configuration review

## Task 1: Sign in and open the incident resources

In this task, you will sign in to Azure and locate the resources associated with your Game Day deployment.

1. Open a browser and go to <https://portal.azure.com>.
2. Sign in with the following lab credentials:
   - **Username:** `<inject key="AzureAdUserEmail"></inject>`
   - **Password:** `<inject key="AzureAdUserPassword"></inject>`
3. After you sign in, confirm that you are working in the correct subscription: **`<inject key="SubscriptionID"></inject>`**.
4. In the Azure portal search bar, search for **Resource groups** and open it.
5. Locate the resource group for your deployment. If multiple resource groups are visible, identify the one associated with the deployment identifier **<strong><inject key="DeploymentID" enableCopy="false"/></strong>**.
6. Open the resource group and review the deployed resources. Identify the App Service, Application Insights resource, Log Analytics workspace, SQL database, and Key Vault.
7. Keep the resource group open in one browser tab so that you can quickly move between incident resources during the investigation.

> [!Tip]
> During an incident, keeping the resource group open helps you pivot quickly between the application, monitoring, and data resources without repeating searches.

## Task 2: Investigate failed requests and dependency trends in Application Insights

In this task, you will use Application Insights to confirm that the checkout problem is linked to a failing backend dependency.

1. From the resource group, open the **Application Insights** resource connected to the retail checkout application.
2. On the Application Insights resource menu, under **Investigate**, select **Failures**.
3. Review the failure trend and identify whether failed requests are present during the current incident window.
4. In the failures experience, select an operation or request with elevated failures that appears related to checkout or order processing.
5. In the details pane, review the summarized insights for that failed operation, paying close attention to these indicators:
   - Response codes
n   - Exception types
   - Failed dependencies
6. Under **Drill into**, select the result count to open sample operations for the failed request.
7. Open one of the suggested or representative samples to launch **End-to-end transaction details**.
8. In the transaction details view, examine the transaction timeline and locate the dependency call that is slow or failing.
9. Select the dependency event and review its properties. Verify whether the dependency type or target indicates SQL-related activity.
10. Return to the Application Insights menu and select **Performance** under **Investigate**.
11. Review the server-side performance data for the same time window.
12. If available, use the **Dependencies** tab or dependency-focused view to find the backend call with elevated duration or failures.
13. Compare the dependency behavior against the failed request behavior and confirm that the application slowdown aligns with dependency degradation rather than only front-end request volume.

> [!Note]
> Microsoft Learn documents that the **Failures** and **Performance** experiences in Application Insights let you drill into sample operations and open **End-to-end transaction details** to inspect dependencies, exceptions, response times, and related telemetry for the same transaction.

> [!Important]
> Do not change any settings yet. At this stage, your goal is to gather evidence and narrow the issue to the most likely dependency path.

![](./media/exercise-02-appinsights-failures.png)

## Task 3: Correlate the failure pattern with Azure SQL monitoring data

In this task, you will validate whether Azure SQL monitoring data supports the dependency findings from Application Insights.

1. Return to the deployment resource group.
2. Open the **Azure SQL Database** resource used by the checkout application.
3. On the database **Overview** page, review the monitoring charts that appear by default.
4. From the resource menu under **Monitoring**, select **Metrics**.
5. Configure the metrics view so you can inspect the same time range that you used in Application Insights.
6. From the **Metric** list, review connection-related signals such as:
   - **Successful Connections**
   - **Failed Connections : System Errors**
   - **Failed Connections : User Errors**
7. Look for signs that successful connections drop or failed connections increase during the incident period.
8. If dimensions are available, inspect the **Error** dimension on failed connection metrics to see whether the failures appear user-correctable or system-related.
9. Compare these Azure SQL metrics with what you observed in Application Insights:
   - Do failed dependencies line up with failed or reduced SQL connections?
   - Does the timing of the SQL connection issue align with the checkout failures?
   - Is the evidence stronger for a database connectivity issue than for a general App Service outage?
10. If your lab environment includes Azure Monitor alerts or a workbook, open those artifacts from the resource group and confirm whether the incident visuals also point to the SQL path.

> [!Note]
> Microsoft Learn lists **Successful Connections**, **Failed Connections : System Errors**, and **Failed Connections : User Errors** as supported Azure SQL Database metrics that can be analyzed in Azure Monitor.

> [!Tip]
> If Application Insights shows request failures but the SQL metrics remain healthy, that usually means you still need to check another dependency or a misconfiguration layer. In this scenario, however, you should see enough evidence to keep following the SQL path.

![](./media/exercise-02-sql-metrics.png)

## Task 4: Record the operational conclusion and prepare for configuration review

In this task, you will summarize the incident findings and define the next investigation step.

1. Return to the Application Insights **Failures** or **Performance** view.
2. Reopen the sample transaction you used earlier if needed.
3. Confirm the following investigation statement is supported by the telemetry you reviewed:
   - Checkout failures correlate with slow or failed backend dependency calls.
   - The dependency path points to Azure SQL connectivity or timeout behavior.
   - The database issue appears to be a likely contributing cause, but the exact root cause still needs configuration and identity review.
4. Document your conclusion in your notes or incident record for the lab.
5. Keep the App Service, Application Insights, and SQL resources available in separate tabs so you can continue into the next exercise efficiently.

<question>

<validation step="monitoring artifacts exist and telemetry signals are available"/>

## Summary

In this exercise, you used Application Insights and Azure SQL monitoring data to correlate user-facing checkout failures with a backend SQL dependency problem. You moved from broad symptom detection to a focused operational hypothesis: the application is struggling on its SQL path, and the next step is to inspect application configuration and secret flow to determine why connectivity is failing.
