# Exercise 06: Validate Recovery and Improve Monitoring

### Estimated Duration: 45 Minutes

## Scenario

The service appears to be recovering, but an operations engineer must do more than apply a fix. You must confirm that the incident is truly resolved, compare pre-fix and post-fix behavior, and improve monitoring so future issues are detected faster.

## Overview

In this exercise, you will review alert state, compare workbook data, assess before-and-after metrics, and define additional monitoring that would reduce future incident response time.

## Objectives

- Task 1: Verify recovery through alerts and workbooks
- Task 2: Compare pre-fix and post-fix metrics
- Task 3: Improve monitoring for future prevention

## Task 1: Verify recovery through alerts and workbooks

In this task, you will confirm that monitoring data supports the claim that the incident is resolved.

1. Open **Monitor** in the Azure portal.
2. Review **Alerts** for the checkout environment.
3. Check whether previously fired alerts for latency, failures, or application health are now resolved or returning to a healthy state.
4. Open the Azure Monitor workbook associated with the lab environment.
5. Review charts that show request rate, response time, failures, and dependency health.
6. Confirm that recent data differs from the incident period in a positive way.

Why this matters:

- Alert recovery indicates that the environment has moved back below critical thresholds.
- Workbooks provide visual confirmation that the platform behavior changed after remediation.
- A resolved incident should show both technical and operational improvement, not only a single successful test.

## Task 2: Compare pre-fix and post-fix metrics

In this task, you will summarize the recovery using evidence.

1. In Application Insights, compare the incident window with the post-remediation window.
2. Record observations for the following:
   - Request volume
   - Failed request trend
   - Server response time
   - SQL dependency success versus failure
   - Any Key Vault access-denied symptoms
3. Build a before-and-after statement using this structure:
   - Before remediation, checkout requests showed elevated latency and higher failure rates.
   - SQL dependencies were failing and contributing to transaction breakdown.
   - Key Vault access problems prevented correct runtime configuration.
   - After remediation, secret access succeeded, SQL dependency health improved, and checkout transactions completed successfully.
4. Confirm that the metrics support the statement with visible trend improvement.

Why this matters:

- Incident closure should be evidence-based.
- Comparing before and after teaches you how each metric participates in root-cause analysis.
- This comparison also helps distinguish a real fix from a temporary or partial improvement.

> [!Important]
> A healthy operations practice requires proof. The combination of successful transactions, lower failure counts, reduced latency, and calmer alert activity is the evidence needed to say the service is restored.

## Task 3: Improve monitoring for future prevention

In this task, you will identify monitoring improvements that would shorten future detection and diagnosis time.

1. In **Monitor**, review existing alert rules for the environment.
2. Identify whether alerts currently cover all of the following areas:
   - Request latency
   - Failed request rate
   - Dependency failure rate
   - Key Vault access failures or secret resolution problems
3. If the lab environment permits, create or update an alert rule for one additional preventive signal, such as:
   - Failed dependency count
   - Server response time threshold
   - Failed request spike
4. Review the workbook and identify one visualization that helps compare dependency health against request health.
5. Consider how you would brief the operations team with the following lessons learned:
   - Customer-facing symptoms must be correlated with backend metrics.
   - Pre-ingested telemetry can reveal incident history immediately.
   - Dependency and identity issues can surface as latency before they appear as hard failures.
   - Recovery must be validated with both metrics and successful business transactions.

> [!Tip]
> The best monitoring strategy catches the issue before customers report it. Alerts on dependency failures and secret-access problems often detect the real cause sooner than waiting for total checkout failure.

<validation step="Checkout workflow healthy and monitoring configured"/>

## Summary

In this exercise, you verified that the checkout service recovered, compared pre-fix and post-fix telemetry, and identified ways to strengthen monitoring for the future. You finished the Game Day by demonstrating not only that the service works again, but also that you can explain the incident timeline, root-cause chain, remediation, and measurable recovery using Azure observability data.
