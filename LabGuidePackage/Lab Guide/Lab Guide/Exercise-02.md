# Exercise 02: Analyze Application Insights and Azure Monitor

### Estimated Duration: 1 Hour

## Scenario

You have confirmed that the checkout application is slow and failing. Now you must determine which telemetry signals explain the degradation. Application Insights and Azure Monitor contain pre-ingested historical data that lets you work backward from customer symptoms to failing dependencies.

## Overview

In this exercise, you will investigate Application Insights **Requests**, **Dependencies**, **Failures**, **Performance**, and related Azure Monitor views. You will compare healthy and unhealthy periods, identify the SQL dependency failure pattern, and explain how dependency problems drive both latency and transaction failure.

## Objectives

- Task 1: Review request and failure telemetry
- Task 2: Analyze dependency and performance patterns
- Task 3: Correlate alerts, trends, and incident timing

## Task 1: Review request and failure telemetry

In this task, you will inspect how the application behaves from the perspective of customer-facing requests.

1. In the Azure portal, open the Application Insights resource for the checkout application.
2. In the left menu, under **Investigate**, select **Failures**.
3. Review the **failure rate trend** and the failed operations table.
4. Identify the request or operation related to checkout that shows the highest failure count.
5. Select the failing operation to review additional details such as response code, exception information, and impacted users.
6. Switch to **Performance** under **Investigate**.
7. Review the list of server operations and identify which operation has the highest duration or most severe latency increase.

What each view tells you:

- **Failures** highlights requests and dependencies that are not succeeding. This is where you verify which business transaction is actually broken.
- **Performance** shows which operations are consuming the most time. Long-running checkout operations are an indicator that the request is blocked or waiting on downstream services.
- **Requests** represent user-triggered transactions reaching the application.

How to interpret the charts:

- If the **checkout** request shows both high latency and high failure count, it means the customer journey is breaking in the most revenue-sensitive path.
- If failures cluster around a specific route or operation rather than all requests equally, the root cause is likely tied to a particular dependency or configuration used only in that workflow.
- If the response-time trend worsens before the failure count peaks, the application may have been timing out or retrying dependencies before fully failing.

Normal versus abnormal guidance:

- A healthy request trend shows mostly successful operations with low variability in duration.
- A problematic trend shows one or more request types deviating sharply with slower duration, increased error responses, or both.

> [!Tip]
> When you investigate an incident, start with the request that matters to the business. In this lab, checkout is more important than background or informational requests because it directly maps to completed purchases.

## Task 2: Analyze dependency and performance patterns

In this task, you will determine whether the slow and failed requests are caused by external dependencies.

1. In Application Insights **Performance**, select a slow checkout operation.
2. Open the **Dependencies** tab for that operation.
3. Review the dependency names, durations, and any failed dependency counts.
4. Identify the dependency representing Azure SQL Database activity.
5. Note whether SQL dependency duration increases during the same period as slow checkout requests.
6. Go back to **Failures** and select the **Dependencies** tab.
7. Review which dependency type has the highest failure count.
8. Confirm whether SQL dependencies are reporting failed calls, timeout-like behavior, or result-code failures.
9. If available, open a representative sample or transaction details view to inspect the end-to-end sequence.

Why the dependency data matters:

- **Dependencies** represent outbound calls from the application to external systems such as databases, APIs, or secret stores.
- If a request is slow because a dependency is slow, the request duration usually mirrors the dependency duration.
- If a request fails because a dependency fails, the request often appears in **Failures** and the corresponding dependency appears in the **Dependencies** breakdown.

How to reason about the SQL pattern:

- When SQL dependency failures rise, checkout requests cannot persist or retrieve required order data.
- If SQL dependency duration is elevated before outright failure, it may indicate repeated retries, authentication delays, connection-string issues, or downstream timeouts.
- The strongest clue in this lab is the correlation between **latency increase** and **SQL dependency failures**. That tells you the application is not simply overloaded; it is struggling to complete an essential backend operation.

What normal values look like conceptually:

- Healthy SQL dependencies should complete consistently and quickly enough that users do not notice delay.
- Dependency-failure counts should remain near zero during normal operations.
- A sharp, sustained rise in dependency failures is abnormal and operationally significant.

> [!Important]
> A request-level symptom tells you that customers are affected. A dependency-level symptom tells you where to look next. In this incident, the SQL dependency is a critical clue because checkout operations depend on successful database interaction.

![](./media/ex02-dependency-analysis.png)

## Task 3: Correlate alerts, trends, and incident timing

In this task, you will use Azure Monitor evidence to build an incident timeline.

1. Open **Monitor** in the Azure portal.
2. Select **Alerts** and review fired alerts associated with the checkout environment.
3. Identify alerts related to latency, failed requests, or application health.
4. Compare the alert fire times to the Application Insights latency and dependency-failure trends.
5. Open the Azure Monitor workbook included with the deployment.
6. Review any charts showing response time degradation, request failures, dependency health, or historical trend overlays.
7. Document the sequence of events using this pattern:
   - Baseline performance was healthy.
   - Response time began to rise.
   - Dependency failures increased.
   - Checkout failures became visible to customers.
   - Alerts fired and escalated the incident.

Why this step matters:

- **Alerts** prove when the platform detected abnormal behavior.
- **Workbook visuals** help compare healthy and unhealthy periods without building custom queries during the incident.
- A good operations engineer does not just know *what* is broken; they can explain *when* it started and *why* the evidence points to a specific subsystem.

How findings lead to the next step:

- You now know the application slowdown is closely linked to a dependency failure pattern.
- SQL dependencies are failing, but you still need to determine *why*.
- The next exercise shifts from telemetry to **configuration investigation**, where you will inspect app settings, connection flow, and Key Vault references used by the application.

<validation step="Telemetry and monitoring data present"/>

## Summary

In this exercise, you used Application Insights and Azure Monitor to move from symptoms to evidence. You reviewed request failures, measured latency, inspected dependency behavior, and correlated alert timing with the incident timeline. Most importantly, you identified that SQL dependency failures align with the degraded checkout experience, giving you a strong direction for configuration and access troubleshooting in the next exercise.
