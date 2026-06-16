# Exercise 03: Inspect application configuration and secret flow

### Estimated Duration: 45 Minutes

## Scenario

The checkout team has already confirmed that customer transactions are failing on the SQL dependency path, but telemetry alone has not explained why the application cannot complete the connection successfully. As the Cloud Operations responder, your next step is to inspect the App Service configuration that controls how the retail checkout application retrieves its database settings and secrets. In this exercise, you will stay inside the Azure portal, review the web app configuration, and identify the broken setting or secret reference that is contributing to the outage.

## Overview

In this exercise, you will review the retail checkout web app configuration in Azure App Service, examine the environment variables used by the application, and verify whether the SQL-related setting is pointing to the correct secret flow. You will compare the configured values with the expected Key Vault reference pattern and confirm where the recovery path must continue.

## Objectives

- Task 1: Open the checkout application configuration in App Service
- Task 2: Inspect application settings and connection strings
- Task 3: Identify the broken secret/configuration reference

## Task 1: Open the checkout application configuration in App Service

In this task, you will sign in to Azure, locate the deployed retail checkout App Service, and open the configuration area used to manage environment variables.

1. Open a browser and go to <https://portal.azure.com>.
2. Sign in with the following credentials:
   - **Username:** `<inject key="AzureAdUserEmail"></inject>`
   - **Password:** `<inject key="AzureAdUserPassword"></inject>`
3. In the Azure portal global search bar, search for **Resource groups** and open the resource group that contains the retail checkout environment for **<inject key="DeploymentID" enableCopy="false"></inject>**.
4. In the resource group, identify the App Service that hosts the retail checkout web application.

   > [!Tip]
   > If several resources are listed, use the **Type** column or the filter bar to narrow the view to **App Service** resources.

5. Select the checkout web app to open its **Overview** page.
6. In the left navigation pane, under **Settings**, select **Environment variables**.
7. Confirm that the page includes both the **App settings** tab and the **Connection strings** tab.

   > [!Note]
   > In Azure App Service, application configuration is managed from **Settings > Environment variables**. App settings and connection strings are hidden by default, and you can selectively reveal values by using **Show value** or **Show values** when your role permits it.

## Task 2: Inspect application settings and connection strings

In this task, you will inspect the configuration values used by the app and determine whether the SQL-related values are set directly or retrieved through Azure Key Vault.

1. On the **Environment variables** page, remain on the **App settings** tab.
2. Review the list of application settings and look for settings related to the checkout app, database connectivity, secret scope, or Key Vault integration.
3. If a SQL-related setting or secret reference is visible, select the row to open its details.
4. Use **Show value** if needed and carefully inspect the value format.
5. Determine whether the value appears to be:
   - A direct secret or plain connection string, or
   - A Key Vault reference using the `@Microsoft.KeyVault(...)` pattern.
6. If the app uses connection strings instead of app settings for SQL connectivity, select the **Connection strings** tab.
7. Review the SQL-related connection string entry and inspect its value format.
8. Record your findings:
   - Which setting controls SQL connectivity for the app?
   - Is the setting name correct for the expected application behavior?
   - Is the value using a valid Key Vault reference or an incorrect/misaligned value?

   > [!Important]
   > Azure App Service supports storing values in **App settings** or **Connection strings**. When a value is integrated with Azure Key Vault, it should appear as a Key Vault reference rather than an exposed literal secret. A malformed name, incorrect secret reference, or mismatched target secret can prevent the app from resolving database connectivity correctly.

9. Compare the SQL-related value with other working configuration entries in the app to spot naming, formatting, or target inconsistencies.
10. Do not make corrective changes yet unless instructed by your lab proctor or succeeding tasks. Your goal in this exercise is to isolate the configuration issue first.

<validation step="Identity/RBAC remediation"/>

## Task 3: Identify the broken secret/configuration reference

In this task, you will confirm the likely configuration fault and prepare for the identity and access remediation that follows in the next exercise.

1. Return to the checkout web app **Overview** page if needed.
2. In the left menu, select **Identity**.
3. Review whether the app has a **System assigned** managed identity enabled, or whether a **User assigned** identity is configured.
4. Make note of the identity state because Key Vault references depend on the application identity having permission to retrieve secrets.
5. Go back to **Settings > Environment variables** and reopen the SQL-related setting or connection string.
6. Verify whether the configuration points to the expected secret flow but still appears unhealthy, indicating that the remaining blocker is likely access to the secret rather than the app code itself.
7. If the reference format, setting name, or target secret appears incorrect, document the issue as part of your incident findings.
8. Summarize the current conclusion:
   - The checkout application depends on App Service configuration for SQL access.
   - That configuration uses, or is expected to use, a secret retrieval flow through Azure Key Vault.
   - The current configuration path is broken or incomplete and must be corrected before the service can recover.

   > [!Tip]
   > A common recovery pattern is: first validate the configuration entry itself, then verify that the managed identity behind the web app has the required Key Vault access. You will address the permission path in the next exercise.

<question>

## Summary

In this exercise, you inspected the retail checkout web app configuration in Azure App Service and traced the SQL dependency issue into the application configuration and secret retrieval path. You verified where the app stores or references its SQL settings, examined whether the value aligns with the expected Key Vault reference model, and confirmed that identity-based secret access is part of the remaining recovery path. In the next exercise, you will correct the identity and RBAC issue that is preventing the application from fully recovering.