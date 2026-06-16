# Exercise 05: Restore Application Functionality

### Estimated Duration: 1 Hour

## Scenario

The root-cause chain is now clear: broken secret access and configuration have disrupted the application’s ability to complete SQL-backed checkout operations. Your goal is to apply the necessary fixes, verify that the application can connect successfully, and confirm that real transactions now succeed.

## Overview

In this exercise, you will validate corrected configuration, restart or refresh the application path if required, test SQL-backed functionality, perform a checkout transaction, and verify that telemetry begins to show recovery.

## Objectives

- Task 1: Confirm corrected configuration and SQL connectivity
- Task 2: Validate successful checkout transactions
- Task 3: Observe post-fix telemetry improvement

## Task 1: Confirm corrected configuration and SQL connectivity

In this task, you will verify that the application can now use the intended configuration and reach its database dependency.

1. Open the App Service resource and review the application settings one more time.
2. Confirm that the configuration value or Key Vault-backed setting associated with SQL access is now valid and resolvable.
3. Restart the App Service if you have not already done so after the access fix.
4. Wait for the application to come back online.
5. Open Application Insights and review the most recent dependency telemetry.
6. Check whether SQL dependency failures have decreased for new attempts.
7. If available, review transaction details for a recent checkout-related request and confirm that the SQL dependency no longer shows the earlier failure pattern.

Why this matters:

- Fixes are not complete until the running application is actually using them.
- Application restarts can help ensure fresh configuration is loaded.
- The goal is not only to remove an error message but to restore a healthy dependency chain from App Service to SQL Database.

What improvement should look like:

- New dependency calls show more successful outcomes.
- Dependency duration becomes more stable.
- Request failures begin to drop for the checkout workflow.

## Task 2: Validate successful checkout transactions

In this task, you will test the business workflow directly.

1. Browse to the checkout application URL from the App Service overview page.
2. Navigate through the retail site to the checkout workflow.
3. Submit a test transaction according to the app experience provided in the lab.
4. Confirm that the checkout completes successfully.
5. If the application surfaces confirmation text or order completion status, record it as evidence of recovery.
6. Repeat one additional transaction if needed to generate fresh success telemetry.

Why this step matters:

- Business recovery is the ultimate success condition.
- Even if infrastructure metrics improve, the incident is not fully resolved until customers can complete purchases again.
- Successful end-user transactions should generate corresponding request and dependency telemetry that reflects healthy behavior.

> [!Tip]
> Always validate both technically and functionally. A dashboard can look better while a critical user journey is still broken. The checkout test confirms the repair from the customer’s perspective.

![](./media/ex05-checkout-success.png)

## Task 3: Observe post-fix telemetry improvement

In this task, you will compare before-and-after telemetry.

1. Return to Application Insights **Performance** and **Failures**.
2. Compare the most recent telemetry window with the earlier incident period.
3. Review these signals:
   - Checkout request success rate
   - Failed request count
   - SQL dependency failure count
   - Request duration / server response time
4. Open the Azure Monitor workbook and compare the pre-fix degradation period with the post-fix period.
5. Confirm that the telemetry supports the recovery narrative:
   - Fewer failed dependencies
   - Faster or stabilizing request duration
   - Successful checkout requests appearing in the data
6. If alerts remain active, note whether they are resolving automatically as healthy data replaces the incident pattern.

Why the metrics improvement matters:

- **Failed dependency count decreasing** shows the underlying backend issue is being removed.
- **Failed requests decreasing** shows customer-visible symptoms are improving.
- **Response time stabilizing** shows the application is no longer waiting excessively on broken downstream operations.
- **Successful checkouts** provide the strongest proof that remediation worked.

<validation step="SQL connectivity restored"/>

## Summary

In this exercise, you completed the remediation workflow by ensuring configuration and access changes took effect, validating SQL-backed application behavior, and confirming that checkout transactions now succeed. You also verified that Application Insights and Azure Monitor are beginning to reflect recovery. In the final exercise, you will formalize the recovery assessment and improve monitoring for future prevention.
