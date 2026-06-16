using namespace System.Net

# Note: $sub (subscription id) and $DID (deployment id) are injected by the platform.
$rg = "rg-retail-checkout-$DID"
$count = 0
$found = $false

# Validation 3: Confirm identity/RBAC remediation has been applied correctly.
# This validator checks that the App Service has a managed identity
# and that the identity has a Key Vault RBAC role assignment at the vault scope.

do {
    $count = $count + 1
    try {
        Set-AzContext -Subscription $sub -ErrorAction Stop

        $webApp = Get-AzWebApp -ResourceGroupName $rg -ErrorAction Stop | Select-Object -First 1
        if (-not $webApp) {
            throw "No App Service was found in resource group '$rg'."
        }

        $principalId = $webApp.IdentityPrincipalId
        if (-not $principalId -and $webApp.Identity) {
            $principalId = $webApp.Identity.PrincipalId
        }

        if (-not $principalId) {
            throw "App Service '$($webApp.Name)' does not have a managed identity enabled."
        }

        $keyVault = Get-AzKeyVault -ResourceGroupName $rg -ErrorAction Stop | Select-Object -First 1
        if (-not $keyVault) {
            throw "No Key Vault was found in resource group '$rg'."
        }

        $roleAssignments = Get-AzRoleAssignment -ObjectId $principalId -Scope $keyVault.ResourceId -ErrorAction SilentlyContinue
        $validRoles = @(
            'Key Vault Secrets User',
            'Key Vault Secrets Officer',
            'Key Vault Administrator'
        )

        $matchedRole = $roleAssignments | Where-Object { $_.RoleDefinitionName -in $validRoles } | Select-Object -First 1

        if ($matchedRole) {
            $found = $true
            $message = @{
                Status  = "Succeeded"
                Message = "App Service '$($webApp.Name)' managed identity '$principalId' has RBAC role '$($matchedRole.RoleDefinitionName)' on Key Vault '$($keyVault.VaultName)' in RG '$rg'."
            } | ConvertTo-Json
        } else {
            $message = @{
                Status  = "Failed"
                Message = "App Service '$($webApp.Name)' managed identity '$principalId' does not have a required Key Vault RBAC role assignment on vault '$($keyVault.VaultName)' in RG '$rg'. Expected one of: $($validRoles -join ', ')."
            } | ConvertTo-Json
        }
        Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
            StatusCode = [HttpStatusCode]::OK
            Body       = $message
        })
    }
    catch {
        $message = @{
            Status  = "Failed"
            Message = "Error during check. Attempt $count of 3. Error: $($_.Exception.Message)"
        } | ConvertTo-Json
        Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
            StatusCode = [HttpStatusCode]::OK
            Body       = $message
        })
        Start-Sleep -Seconds 10
    }
} while ($count -lt 3 -and -not $found)

# Post-loop: if every attempt failed, emit a final failure JSON so CloudLabs
# always sees a structured result.
if (-not $found) {
    $message = @{
        Status  = "Failed"
        Message = "Identity/RBAC remediation not found in RG '$rg' after 3 attempts."
    } | ConvertTo-Json
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
        StatusCode = [HttpStatusCode]::OK
        Body       = $message
    })
}
