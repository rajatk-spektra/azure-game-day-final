# Exercise 04: Resolve identity and access required for recovery

### Estimated Duration: 45 Minutes

## Scenario

The Cloud Operations team has confirmed that the retail checkout application is failing on a backend dependency path. In the previous investigation, you identified that the app relies on Azure App Service configuration and secret retrieval to reach the SQL backend correctly. In this phase of the incident, you must verify the application identity and correct the missing access path that prevents the web app from reading the secret it needs from Azure Key Vault. Until this access issue is fixed, checkout transactions will continue to fail even if the application setting value itself looks correct.

## Overview

In this exercise, you will use the Azure portal to inspect the App Service managed identity, review the Key Vault access model, assign the required role or permission path, and confirm that the application can resolve its secret reference successfully. You will stay in the Azure portal throughout the exercise and use monitoring signals to verify that the identity remediation supports recovery.

## Objectives

- Task 1: Sign in and locate the affected application identity
- Task 2: Inspect Key Vault authorization and identify the missing access path
- Task 3: Grant the required permission and verify secret resolution

## Task 1: Sign in and locate the affected application identity

In this task, you will sign in to Azure, open the deployed checkout application, and inspect the managed identity used by the web app.

1. Open a browser and go to <https://portal.azure.com>.
2. Sign in with the following lab credentials:
   - **Username:** <inject key="AzureAdUserEmail"></inject>
   - **Password:** <inject key="AzureAdUserPassword"></inject>
3. Make sure you are working in the correct subscription:
   - **Subscription:** <inject key="SubscriptionID"></inject>
   - **Tenant:** <inject key="TenantID"></inject>
4. In the Azure portal search bar, search for **App Services**, and then open the checkout web app resource associated with **<strong><inject key="DeploymentID" enableCopy="false"></inject></strong>**.
5. On the App Service resource menu, under **Settings**, select **Identity**.
6. On the **System assigned** tab, review the current identity status.
7. Confirm whether the system-assigned managed identity is enabled.
   - If the identity is already enabled, note the **Object (principal) ID** because this is the security principal you will authorize against the dependent service.
   - If the identity is disabled, switch **Status** to **On**, select **Save**, and wait for the update to complete.
8. Record the principal information shown on the page so you can recognize the same application identity when assigning access later.

> [!Important]
> Azure App Service uses its system-assigned managed identity by default for Key Vault references unless the app is explicitly configured to use a user-assigned identity.

> [!Tip]
> If you are unsure which App Service belongs to your environment, look for the resource group or naming pattern that includes your deployment identifier **<strong><inject key="DeploymentID" enableCopy="false"></inject></strong>**.

## Task 2: Inspect Key Vault authorization and identify the missing access path

In this task, you will check whether the application identity has the permissions required to read secrets from Azure Key Vault.

1. In the Azure portal search bar, search for **Key vaults**, and open the Key Vault associated with the same deployment.
2. On the Key Vault resource menu, review the left navigation and locate the access area:
   - If the vault is using Azure RBAC, use **Access control (IAM)**.
   - If the vault is using the legacy vault permission model, use **Access policies**.
3. First, confirm the permission model in use:
   - On the Key Vault menu, select **Properties** or review the overview details.
   - Identify whether the vault uses **Azure role-based access control** or **Vault access policy**.
4. If the vault uses **Azure RBAC**:
   1. Select **Access control (IAM)**.
   2. Select **View my access** or **Role assignments**.
   3. Search for the App Service identity you noted in Task 1.
   4. Confirm whether the app has a role such as **Key Vault Secrets User** at the vault scope.
5. If the vault uses **Vault access policy**:
   1. Select **Access policies**.
   2. Review the listed policies for the App Service managed identity.
   3. Confirm whether the identity has at least **Get** permission for **Secret permissions**.
6. After reviewing the Key Vault permissions, return to the App Service resource.
7. On the App Service menu, select **Settings** > **Environment variables**.
8. Review the **App settings** and **Connection strings** tabs for any setting that uses a Key Vault reference, such as a value beginning with `@Microsoft.KeyVault(...)`.
9. Open the setting used by the checkout application for SQL or secret-backed configuration and inspect its status.
10. If the reference shows an error or unresolved state, note the message. This is your evidence that the configuration depends on an identity or permission fix.

> [!Note]
> In App Service, an unresolved Key Vault reference often indicates that the reference syntax is correct, but the application identity does not currently have permission to read the secret.

> [!Tip]
> If the app uses a SQL connection setting, it may appear under **Connection strings** instead of **App settings**. App Service supports both locations depending on how the application was configured.

<question>

## Task 3: Grant the required permission and verify secret resolution

In this task, you will apply the missing authorization and confirm that the checkout application can now retrieve its secret successfully.

1. Return to the Key Vault resource.
2. Apply the correct access method based on the permission model you identified earlier:

### If the Key Vault uses Azure RBAC

3. Select **Access control (IAM)**.
4. Select **Add** > **Add role assignment**.
5. In the role list, select **Key Vault Secrets User**, and then select **Next**.
6. For member type, choose the option that lets you assign access to a **Managed identity**.
7. Browse for the App Service resource or managed identity associated with the checkout web app.
8. Select the managed identity, review the assignment, and complete the role assignment.

### If the Key Vault uses Vault access policies

3. Select **Access policies**.
4. Select **+ Create** or **Add Access Policy**.
5. Under **Secret permissions**, grant at least **Get**.
6. Select the App Service managed identity as the principal.
7. Save the new access policy.

9. Wait a few moments for the permission change to propagate.
10. Return to the App Service resource.
11. Go again to **Settings** > **Environment variables**.
12. Open the Key Vault-backed setting or connection string you inspected earlier.
13. Confirm that the reference now resolves successfully or no longer shows the earlier access error.
14. If needed, select **Apply** to save any pending configuration updates.
15. From the App Service overview page, use **Restart** to restart the web app so the application refreshes its configuration state.
16. After the restart completes, open **Application Insights** from the App Service or related monitoring resource.
17. Review failures, dependency trends, or transaction views and look for signs that secret access and downstream SQL calls are recovering.
18. If the lab environment provides a front-end application URL, browse to the site and attempt another checkout validation path.
19. Confirm that the application is now able to proceed further in the transaction flow than before the access fix.

> [!Important]
> Role assignments in Azure can take a short time to propagate. If the Key Vault reference still shows an error immediately after the assignment, wait a minute and refresh the page before assuming the fix failed.

> [!Note]
> App Service may continue to show older telemetry for a short period. Focus on whether fresh dependency calls begin to succeed after the identity fix and restart.

<validation step="identity/RBAC remediation"/>

## Summary

In this exercise, you verified the checkout app's managed identity, confirmed that the Key Vault authorization path was incomplete, and granted the access required for the application to read its secret-backed configuration. This remediation removes a key blocker in the recovery chain and prepares the service for full validation of SQL connectivity and end-to-end checkout success in the next phase.