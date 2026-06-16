# Exercise 06: Harden monitoring and operational readiness

### Estimated Duration: 45 Minutes

## Scenario

The checkout platform is processing transactions again, but the Cloud Operations team still has one important responsibility before closing the incident. The original outage was allowed to grow because the team did not have clear proactive alerting, fast notification routing, or an at-a-glance operational dashboard focused on checkout reliability. In this exercise, you will improve the monitoring posture so the team can detect a recurrence earlier and respond faster.

## Overview

In this exercise, you will use Azure Monitor and related portal experiences to improve the operational readiness of the retail checkout solution. You will review current alert coverage, create or update an action group, tune alert rules for application reliability signals, and confirm that workbook visibility supports ongoing monitoring.

## Objectives

- Task 1: Review the recovered environment and identify monitoring gaps
- Task 2: Create or update an Azure Monitor action group
- Task 3: Create or tune proactive alert rules for the checkout service
- Task 4: Review workbook visibility and finalize incident readiness

## Task 1: Review the recovered environment and identify monitoring gaps

In this task, you will confirm the service is healthy and identify which monitoring controls should be strengthened.

1. Sign in to the Azure portal at <https://portal.azure.com> using the following credentials:
   - Username: <inject key="AzureAdUserEmail"></inject>
   - Password: <inject key="AzureAdUserPassword"></inject>

2. In the Azure portal global search bar, search for and open **Resource groups**.

3. Locate the resource group associated with your deployment. If needed, use your deployment identifier **<inject key="DeploymentID" enableCopy="false"/>** to help identify the correct lab resources.

4. Open the resource group that contains the retail checkout application resources.

5. Review the core recovered resources, including the following where available:
   - The Azure App Service hosting the checkout application
   - Application Insights
   - Log Analytics workspace
   - Azure SQL Database
   - Key Vault

6. Open the **App Service** resource for the retail checkout web application.

7. In the left menu, review **Monitoring** options such as **Metrics**, **Alerts**, and **Diagnose and solve problems**.

8. Confirm that the application is running and that the configuration changes from earlier exercises remain in place.

9. Open the connected **Application Insights** resource and review the recent telemetry window.

10. Check for improved health indicators such as:
    - Lower failed request volume
    - Reduced dependency failures
    - More stable response times
    - Fewer or no recent checkout transaction failures

11. Make note of the signals that would have been most useful for earlier detection of the outage, such as failed requests, dependency failures, server response time, or availability degradation.

> [!Note]
> Azure Monitor alert rules can be created either from **Monitor > Alerts** or from the specific resource by opening **Alerts** and then selecting **+ Create > Alert rule**.

![](./media/ex06-task01-monitoring-review.png)

## Task 2: Create or update an Azure Monitor action group

In this task, you will create or review an action group so alert rules can notify operators when reliability thresholds are exceeded.

1. In the Azure portal, search for and open **Monitor**.

2. In the left menu, select **Alerts**.

3. Select **Action groups**.

4. Review whether the environment already contains an action group for the checkout workload.

5. If no suitable action group exists, select **Create**.

6. On the **Basics** tab, configure the action group with values similar to the following:
   - **Subscription**: <inject key="SubscriptionID"></inject>
   - **Resource group**: select the lab resource group
   - **Region**: choose the same region as the deployed monitoring resources when practical
   - **Action group name**: a clear name such as `checkout-ops-ag`
   - **Display name**: a shorter operator-friendly name such as `CheckoutOps`

7. Select **Next: Notifications**.

8. Add at least one notification method. If your lab environment permits email entry, configure an email notification using your lab account or the instructor-directed value. If notification entry is already preconfigured in the lab, review the existing notification instead of replacing it.

9. Select **OK** to add the notification.

10. Optionally review the **Actions** tab, but do not add advanced actions unless directed by the lab environment.

11. Select **Review + create**, then select **Create**.

12. If an existing action group is already present, open it and review whether its name, scope, and notification configuration are appropriate for checkout incident response.

13. If available in your environment, use the **Test** action on the action group to confirm it can be exercised successfully.

> [!Tip]
> The display name is what commonly appears in notifications, so keep it short and recognizable.

![](./media/ex06-task02-action-group.png)

## Task 3: Create or tune proactive alert rules for the checkout service

In this task, you will create or refine alert rules that help the team detect a recurring checkout degradation quickly.

1. Remain in **Monitor > Alerts**.

2. Select **+ Create** and then select **Alert rule**.

3. For **Scope**, select the resource that best matches the signal you want to monitor. Use one or more of the following based on what is available in the lab:
   - The App Service resource for platform or HTTP-related metrics
   - The Application Insights resource for application behavior metrics
   - The Log Analytics workspace if the lab includes log-based monitoring patterns

4. Select **Condition** and review the available signals.

5. Create at least one alert rule that would have helped detect the original incident. Examples include:
   - Failed requests above a defined threshold
   - Server response time above a defined threshold
   - Dependency failures above a defined threshold

6. If you are using a metric-based rule, configure the condition with sensible values for the lab, such as:
   - **Aggregation type**: Count, Average, or another suitable option
   - **Operator**: Greater than
   - **Threshold value**: based on the recent incident pattern
   - **Check every**: an interval such as 1 or 5 minutes
   - **Lookback period**: a short operational window such as 5 or 15 minutes

7. Select the **Actions** tab.

8. Attach the action group you created or reviewed in the previous task.

9. On the **Details** tab, configure the alert rule with a clear operational name, an appropriate severity, and confirm it is enabled upon creation.

10. Select **Review + create**, then select **Create**.

11. If the environment already includes precreated alert rules, review them from **Alerts > Alert rules** and improve one of the following where needed:
   - Threshold sensitivity
   - Evaluation frequency
   - Severity
   - Attached action group
   - Naming clarity and description

12. After saving your changes, return to the **Alert rules** list and confirm the rule status is enabled.

13. Record which signal you selected and explain briefly why it is useful for early outage detection.

<question>

> [!Important]
> Alert thresholds should be strict enough to catch real degradation, but not so sensitive that they create unnecessary noise during normal operation.

![](./media/ex06-task03-alert-rules.png)

## Task 4: Review workbook visibility and finalize incident readiness

In this task, you will confirm that operators have a usable dashboard or workbook experience for ongoing monitoring and complete your operational handoff.

1. In the Azure portal, open **Monitor**.

2. Select **Workbooks**.

3. Review the available workbook gallery and any workbook already associated with the lab environment.

4. If a workbook for the checkout solution already exists, open it and review whether it surfaces the most useful incident-response signals, such as:
   - Request volume
   - Failed requests
   - Dependency failures
   - Response time trends
   - Resource health context

5. If you are instructed to create or save a workbook variation, open an existing workbook or start a new one, switch to **Edit** mode if needed, and add or reorganize visuals that make outage triage easier.

6. Select **Save** and provide the required values such as title, subscription, resource group, and location if you created or modified a workbook.

7. Return to the App Service resource and, if instructed by your facilitator, perform a controlled **Restart** of the web app to ensure the service remains healthy after the monitoring changes.

8. Recheck Application Insights and the application experience to confirm the checkout platform is still functioning normally.

9. Verify that the environment now has the following operational improvements:
   - A usable action group
   - At least one meaningful enabled alert rule
   - Workbook or dashboard visibility for ongoing health review
   - A clearly recovered and observable service state

10. Document the final readiness outcome for the operations team: the service is restored, telemetry is healthy, and proactive detection is improved.

<validation step="Confirm the checkout service is restored and alerting/observability configuration is present"/>

![](./media/ex06-task04-workbook-review.png)

## Summary

In this exercise, you improved the operational readiness of the retail checkout application after recovery. You reviewed the recovered service, configured or validated an Azure Monitor action group, created or tuned alert rules for key reliability signals, and confirmed workbook visibility for ongoing incident response. The environment is now not only restored, but better prepared to detect and respond to future degradation more quickly.
