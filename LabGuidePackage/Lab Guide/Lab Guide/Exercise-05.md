# Exercise 05: Restore service health and validate end-to-end checkout flow

### Estimated Duration: 45 Minutes

## Scenario

You have already investigated the checkout incident, identified the broken configuration path, and corrected the identity and access issue that was blocking the application from retrieving the right secret material. Now the Cloud Operations team must complete the recovery by confirming that the checkout application is using the corrected configuration, refreshing the app state, and validating that customers can successfully complete transactions again.

## Overview

In this exercise, you will return the retail checkout application to a healthy state from the Azure portal. You will verify the App Service configuration, confirm that the Key Vault reference is resolving correctly, restart the application so the updated settings are reloaded, and validate the end-to-end checkout experience by checking telemetry and the live application.

## Objectives

- Task 1: Verify the corrected checkout configuration in App Service
- Task 2: Refresh the application and validate dependency health
- Task 3: Confirm successful checkout transactions end to end

## Task 1: Verify the corrected checkout configuration in App Service

In this task, you will sign in to Azure, locate the deployed checkout application, and confirm that the application setting or connection string now points to the intended secret and no longer reflects the broken configuration.

1. Open a browser and sign in to the [Azure portal](https://portal.azure.com) using the following credentials:
   - **Username:** `<inject key="AzureAdUserEmail"></inject>`
   - **Password:** `<inject key="AzureAdUserPassword"></inject>`

2. In the Azure portal, confirm that you are working in the correct subscription by checking **<inject key="SubscriptionID"></inject>**.

3. Use the top search bar to locate the resource group or the App Service associated with your deployment. When prompted to identify your environment, use the deployment identifier shown in **<inject key="DeploymentID" enableCopy="false"/>**.

4. Open the checkout web application's **App Service** resource.

5. In the left menu, go to **Settings > Environment variables**.

6. Review both the **App settings** and **Connection strings** tabs, depending on where the checkout application stores its SQL-related value.

7. Locate the setting used by the application for database or secret retrieval. Confirm that the value is no longer an obviously broken entry and now uses the expected Key Vault reference format such as `@Microsoft.KeyVault(...)` or the corrected SQL-related setting expected by the scenario.

8. If the setting is a Key Vault reference, select **Edit** for that setting and review the status information in the portal. Confirm that the reference resolves successfully and does not show a syntax or access error.

> [!Note]
> Microsoft Learn notes that unresolved Key Vault references remain visible as the literal `@Microsoft.KeyVault(...)` string and the **Edit** dialog shows status details for the reference. This is a fast portal-based way to confirm whether the application can retrieve the secret correctly.

9. If you still see an error status, re-check the secret name, reference syntax, and the managed identity access you corrected in the previous exercise before proceeding.

<validation step="Identity/RBAC remediation"/>

## Task 2: Refresh the application and validate dependency health

In this task, you will make sure App Service reloads the corrected configuration and then verify that SQL dependency calls are recovering.

1. Stay in the App Service resource for the checkout application.

2. Select **Overview** from the left menu.

3. From the command bar, select **Restart**, and then confirm the restart.

> [!Important]
> According to Microsoft Learn, any configuration change to an App Service app causes an app restart and an immediate refetch of referenced secrets. Restarting after the fix helps ensure the application reloads the corrected Key Vault reference and current app configuration.

4. Wait for the app restart to complete.

5. In the App Service left menu, open **Diagnose and solve problems**.

6. Under **Availability and Performance**, review relevant detectors such as **Web app down** and, if available in your environment, **Key Vault Application Settings Diagnostics**.

7. Confirm that the detector no longer reports the same blocking issue you observed earlier in the incident.

8. Next, open the connected **Application Insights** resource for the checkout application.

9. Review **Failures**, **Performance**, and **Dependencies** for the most recent time range.

10. Look for evidence that SQL dependency failures are decreasing and successful dependency calls are increasing after the restart and configuration correction.

11. If needed, adjust the time range to the last 30 minutes or 1 hour so you can clearly compare failure activity before and after the fix.

> [!Tip]
> Focus on trend direction, not just a single event. A healthy recovery should show fewer failed dependencies, improving response times, and new successful requests arriving after the remediation.

<validation step="Application-to-SQL connectivity"/>

## Task 3: Confirm successful checkout transactions end to end

In this task, you will validate the business outcome by opening the retail checkout application and completing the final service checks.

1. Return to the checkout application's **App Service** **Overview** page.

2. Select the application **URL** to open the retail checkout site in a new browser tab.

3. Browse the storefront and perform the guided checkout flow provided in the lab environment.

4. Confirm that the checkout request now completes successfully and that you no longer see the failure symptoms from the beginning of the lab, such as transaction errors, timeout behavior, or repeated retry failures.

5. Return to **Application Insights** and review the most recent request and dependency telemetry.

6. Confirm that recent checkout-related requests show successful outcomes and that associated SQL dependency calls are completing successfully.

7. If your environment includes **Live Metrics**, open it and watch for stable request activity and reduced failure indicators while you exercise the app.

8. Record the final recovery outcome for the incident: the application can retrieve its required configuration, access the necessary dependency, and process checkout transactions successfully.

<question>

<validation step="Checkout service restored"/>

## Summary

In this exercise, you completed the service recovery for the retail checkout application. You confirmed that the corrected App Service configuration was in place, verified that Key Vault references and dependency access were working, restarted the app so it reloaded the fixed settings, and validated successful end-to-end checkout transactions through both the application experience and Azure telemetry. The incident is now resolved, and the service is ready for the operational hardening work in the next exercise.
