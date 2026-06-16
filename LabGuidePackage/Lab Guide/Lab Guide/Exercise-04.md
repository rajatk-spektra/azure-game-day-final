# Exercise 04: Resolve Identity and Access Issues

### Estimated Duration: 50 Minutes

## Scenario

Your investigation indicates that the checkout application cannot reliably retrieve required secrets, and that this failure is contributing to SQL dependency problems. To restore normal behavior, you must verify the application identity and grant the correct access to Key Vault.

## Overview

In this exercise, you will inspect the App Service managed identity, review the Key Vault permission model, assign the required role or permission, and confirm that the access issue has been remediated.

## Objectives

- Task 1: Inspect the managed identity used by the application
- Task 2: Grant the required Key Vault access
- Task 3: Verify identity remediation

## Task 1: Inspect the managed identity used by the application

In this task, you will confirm which identity the application uses to access Azure services.

1. Open the checkout App Service resource.
2. In the left menu, select **Settings** > **Identity**.
3. Review whether **System assigned** managed identity is enabled.
4. Note the **Object (principal) ID** or principal details for the application identity.
5. If a user-assigned identity is present in the lab environment, review whether the app is configured to use it for Key Vault reference operations.
6. Return to the App Service configuration settings and review whether the app appears to rely on Key Vault references.

Why this matters:

- App Service uses a managed identity to authenticate to Key Vault without storing passwords or connection secrets in configuration.
- If the identity is missing or lacks authorization, Key Vault references cannot resolve.
- Without secret access, the application may be unable to build valid SQL connectivity settings.

> [!Tip]
> In production, it is common to see a healthy-looking application with a broken dependency path because identity exists but has insufficient permissions. Always verify both identity presence and authorization scope.

## Task 2: Grant the required Key Vault access

In this task, you will remediate the access problem directly.

1. Open the Azure Key Vault resource used by the application.
2. Determine the vault permission model:
   - **Access control (IAM)** for Azure RBAC
   - **Access policies** for classic Key Vault permissions
3. If the vault uses **Azure RBAC**:
   - Open **Access control (IAM)**.
   - Select **Add** > **Add role assignment**.
   - Choose the **Key Vault Secrets User** role.
   - Assign the role to the managed identity of the App Service.
4. If the vault uses **Access policies**:
   - Open **Access policies**.
   - Create or update a policy for the App Service managed identity.
   - Grant at least **Get** permission for secrets.
5. Save the changes.
6. Wait a short period for permissions to propagate.

Optional CLI validation from Cloud Shell or the lab VM:

```bash
# Example pattern using values from your portal session
az role assignment create \
  --role "Key Vault Secrets User" \
  --assignee "<copy the App Service managed identity principal ID from the Identity pane>" \
  --scope "<copy the Key Vault resource ID from the Key Vault Overview pane>"
```

Why this fixes the problem:

- Key Vault references require the application identity to read the referenced secret.
- The **Key Vault Secrets User** role is the standard RBAC role for reading secret values.
- Once the identity can retrieve the secret, the application can resolve its runtime configuration and proceed with downstream database operations.

> [!Important]
> Grant only the minimum required permission. The application needs to read secrets, not manage or rotate them. Least privilege improves security while still enabling the workload.

## Task 3: Verify identity remediation

In this task, you will confirm that the access issue has been corrected.

1. Return to the App Service configuration view.
2. Refresh the page and recheck any Key Vault reference status indicators.
3. Open Application Insights and review whether new Key Vault-related failures begin to decline.
4. Review recent traces, dependencies, or failures to confirm the application is no longer blocked at secret retrieval.
5. If required, restart the App Service so the application reloads configuration and retries the dependency path.

How this connects to the incident:

- Identity remediation removes a critical blocker in the application startup or runtime configuration path.
- If secret retrieval succeeds, the application can use the intended configuration for SQL access.
- This should reduce error propagation into the checkout transaction path and prepare the environment for full functional validation in the next exercise.

<validation step="Identity remediation completed"/>

## Summary

In this exercise, you confirmed which managed identity the checkout application uses and granted the access needed to read secrets from Key Vault. This directly addresses the configuration-access failure identified in earlier exercises. In the next exercise, you will verify that SQL connectivity is restored and that checkout transactions complete successfully again.
