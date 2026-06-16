# Exercise 03: Investigate Configuration Problems

### Estimated Duration: 50 Minutes

## Scenario

Telemetry shows that checkout requests are slow and that SQL dependencies are failing. Before changing permissions, you need to understand how the application is configured to access its downstream services and whether the current configuration explains the failure path.

## Overview

In this exercise, you will inspect App Service application settings, connection information, and Key Vault reference usage. You will connect the telemetry evidence to the application configuration model and determine why the current setup causes checkout failures.

## Objectives

- Task 1: Inspect App Service application configuration
- Task 2: Review Key Vault references and secret resolution
- Task 3: Connect configuration findings to telemetry symptoms

## Task 1: Inspect App Service application configuration

In this task, you will review the runtime configuration used by the checkout application.

1. Open the App Service resource for the checkout application.
2. In the left menu, select **Settings** > **Environment variables** or **Configuration** depending on the portal view.
3. Review the application settings and connection-related values.
4. Identify settings that appear to define:
   - SQL connection behavior
   - Secret or configuration references
   - Any environment-specific values used by checkout
5. Look for settings that use Key Vault reference syntax rather than storing a raw secret directly.
6. Record any settings that appear unresolved, invalid, or inconsistent with the expected checkout workflow.

Why this matters:

- App Service application settings become environment variables for the running application.
- If a required setting is missing, malformed, or points to an inaccessible secret, the application can fail even when the code is healthy.
- The telemetry you saw in Application Insights is often the runtime result of these configuration values being wrong or unavailable.

What normal looks like:

- Required connection settings exist and point to valid resources.
- Secret-backed values resolve successfully rather than staying broken or unavailable.
- The checkout application can read configuration needed to connect to its database and supporting services.

> [!Note]
> Configuration errors frequently create confusing symptoms. A bad setting can appear as a SQL problem, but the deeper issue may be that the application never received the secret needed to build a valid connection.

## Task 2: Review Key Vault references and secret resolution

In this task, you will determine whether Key Vault-backed configuration is resolving correctly.

1. In the App Service configuration settings, inspect any Key Vault reference values.
2. Identify whether the referenced secret appears to be intended for database connectivity or another critical checkout dependency.
3. Check for status indicators in the portal that suggest the reference cannot be resolved.
4. Open the Azure Key Vault resource used by the application.
5. Review the **Overview** page and then inspect relevant monitoring or diagnostic data if available.
6. In Azure Monitor or Key Vault monitoring views, look for access-denied or failed secret retrieval events.
7. Compare the timing of Key Vault access failures with the SQL dependency failure timeline you identified earlier.

How configuration flows through the application:

- The application reads app settings from App Service at runtime.
- Some app settings may use **Key Vault references**, which means App Service must resolve the secret value from Azure Key Vault.
- The application then uses that resolved value to build connection information or other runtime configuration.
- If the secret cannot be resolved, the application may receive no usable value, an invalid value, or a failure during startup or execution.

Why the current configuration causes checkout failures:

- If the secret used for SQL connectivity cannot be retrieved, checkout requests may fail when they attempt database work.
- The application might spend extra time retrying or waiting on dependency initialization, which explains elevated response times.
- Once retries are exhausted or a required operation cannot continue, the request fails, which matches the Application Insights pattern you already observed.

> [!Important]
> Key Vault access failures and SQL failures can be part of the same chain. If the application cannot retrieve the secret that enables SQL access, the database failure you see is a downstream consequence of a configuration-access problem.

![](./media/ex03-keyvault-reference.png)

## Task 3: Connect configuration findings to telemetry symptoms

In this task, you will summarize the root-cause chain based on what you have learned so far.

1. Return to Application Insights and revisit the **Dependencies** and **Failures** views.
2. Compare the configuration issue you identified with the request and dependency symptoms.
3. Build a root-cause statement using the following structure:
   - The application depends on a secret or configuration value stored in Key Vault.
   - The current runtime identity or configuration is not allowing that value to resolve correctly.
   - Without the required value, SQL connectivity or checkout logic fails.
   - As a result, response times rise and checkout transactions fail.
4. Write down the specific remediation you expect to perform next, such as fixing identity access, RBAC, or Key Vault permissions.

How findings lead to the next step:

- You have enough evidence to move from investigation into action.
- The next exercise focuses on the **managed identity** used by App Service and the authorization required for Key Vault secret access.
- Fixing identity and access is the most direct way to remove the secret-resolution blocker and allow the application to recover.

## Summary

In this exercise, you inspected how configuration flows into the checkout application and linked App Service settings to Key Vault-backed secret retrieval. You established that the incident is not only a database symptom; it is also a configuration and secret-resolution problem. In the next exercise, you will directly remediate the managed identity and authorization issue blocking the application.
