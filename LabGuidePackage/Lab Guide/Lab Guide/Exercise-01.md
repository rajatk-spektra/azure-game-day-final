# Exercise 01: Understand the Business Impact

### Estimated Duration: 45 Minutes

## Scenario

The checkout incident is already affecting customers. Before changing anything in production, you must determine how severe the issue is, how broadly it is affecting users, and whether the symptoms point to an application-side slowdown, a dependency problem, or both.

## Overview

In this exercise, you will sign in to the Azure portal, locate the application resources for deployment **<inject key="DeploymentID" enableCopy="false"/>**, review the customer-impact signals, and interpret the top-level metrics that show why the retail business is under pressure.

## Objectives

- Task 1: Sign in and locate the incident resources
- Task 2: Review customer-impact signals and dashboards
- Task 3: Interpret request and response-time metrics

## Task 1: Sign in and locate the incident resources

In this task, you will access the Azure portal and identify the resources that belong to your Game Day environment.

1. Open <https://portal.azure.com>.
2. Sign in using:
   - Username: `<inject key="AzureAdUserEmail"></inject>`
   - Password: `<inject key="AzureAdUserPassword"></inject>`
3. In the top search bar, search for **Resource groups** and open the service.
4. Locate the resource group associated with deployment **<inject key="DeploymentID" enableCopy="false"/>**.
5. Open the resource group and identify the following resources:
   - App Service for the checkout application
   - Application Insights resource
   - Log Analytics workspace
   - Azure SQL Database
   - Key Vault
   - Alert rules or workbook resources

> [!Tip]
> Resource discovery is an important first-response step. Before investigating metrics, ensure you know which monitored application, database, and secrets store belong to the incident. Misidentifying the environment leads to misleading conclusions.

![](./media/ex01-task01-resource-group.png)

## Task 2: Review customer-impact signals and dashboards

In this task, you will establish the business context of the incident.

1. Open the App Service resource for the checkout application.
2. On the **Overview** page, review the application URL and browse to the site in a new tab.
3. Confirm that the site is reachable, but observe that the user experience is degraded or checkout behavior is unreliable.
4. Return to the Azure portal and open the Application Insights resource linked to the application.
5. On the **Overview** page, review the high-level charts such as server requests, failed requests, and server response time.
6. Open the Azure Monitor workbook included with the deployment if one is present in the resource group or linked from monitoring resources.
7. Review the historical visualizations that show when performance degradation began.

What to look for:

- **Customer complaints or business narrative** indicate that slow checkout is not only technical noise; it is directly affecting revenue-generating transactions.
- **Request volume** tells you whether the application is still receiving demand. If requests continue while failures rise, customers are attempting to purchase but are not succeeding.
- **Failed requests** show the count or trend of operations that did not complete successfully.
- **Server response time** shows how long the application takes to respond. Rising latency often appears before or alongside outright failures.

Normal versus abnormal guidance:

- A healthy checkout application usually shows stable request traffic with low failed-request counts.
- Response time should typically remain near a steady baseline rather than spiking sharply over a short period.
- A sudden increase in latency together with customer complaints usually means users are experiencing visible slowness, retries, or abandoned purchases.

> [!Important]
> A rise in request volume alone is not necessarily a problem. It becomes a business incident when the same traffic is accompanied by slower responses and a higher failure rate. That combination means the system is accepting customer demand but failing to convert it into successful transactions.

<question>

## Task 3: Interpret request and response-time metrics

In this task, you will read the top-level metrics as an operations engineer and decide what they imply.

1. In Application Insights, stay on **Overview** or open **Performance** under **Investigate**.
2. Review the **Server requests** trend.
3. Review the **Server response time** trend.
4. Compare the time periods where response time increases against the time periods where failed requests begin to rise.
5. Record your findings based on the following questions:
   - Is the application still serving traffic?
   - Did latency increase before, during, or after request failures?
   - Does the data suggest a front-end-only slowdown, or a deeper service dependency issue?
6. Open **Alerts** from the Application Insights or Azure Monitor context and review any fired alerts related to latency or failures.
7. Note the approximate incident timeline shown by the alert history.

Why these metrics matter:

- **Server requests** measure incoming workload. This helps you distinguish between “no traffic” and “traffic with poor outcomes.”
- **Server response time** measures duration from the application perspective. If it rises while request volume remains normal, the application is struggling to process work efficiently.
- **Failed requests** quantify how often customers receive unsuccessful outcomes.
- **Alert history** shows when the environment first crossed an operational threshold and how Azure Monitor escalated the issue.

How findings lead to the next step:

- If response times are elevated and failed requests are increasing, you know the incident is real and active.
- If the slowdown correlates with the same period as rising failures, you likely need to inspect **dependencies** instead of only the front-end code path.
- This is why the next exercise focuses on Application Insights requests, dependencies, failures, availability, and transaction details.

> [!Note]
> High response time often means the application is waiting on something else, such as a database or secret retrieval operation. That is why latency is one of the best early indicators of hidden dependency trouble.

<validation step="Application deployed and reachable"/>

## Summary

In this exercise, you confirmed that the incident has real business impact, identified the resources for deployment **<inject key="DeploymentID" enableCopy="false"/>**, and interpreted the top-level monitoring signals. You verified that the application is receiving traffic, that response times are elevated beyond a healthy baseline, and that failures are rising in a way that affects checkout success. In the next exercise, you will drill deeper into Application Insights and Azure Monitor telemetry to find the dependency pattern driving the incident.
