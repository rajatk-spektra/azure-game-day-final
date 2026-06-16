using namespace System.Net

# Note: $sub (subscription id) and $DID (deployment id) are injected by the platform.
$rg = "rg-retail-checkout-$DID"
$count = 0
$found = $false

function Get-FirstResourceByType {
    param(
        [string]$ResourceGroupName,
        [string]$ResourceType
    )

    Get-AzResource -ResourceGroupName $ResourceGroupName -ResourceType $ResourceType -ErrorAction SilentlyContinue | Select-Object -First 1
}

do {
    $count = $count + 1
    try {
        Set-AzContext -Subscription $sub -ErrorAction Stop

        $webAppResource = Get-FirstResourceByType -ResourceGroupName $rg -ResourceType "Microsoft.Web/sites"
        $workspaceResource = Get-FirstResourceByType -ResourceGroupName $rg -ResourceType "Microsoft.OperationalInsights/workspaces"
        $appInsightsResource = Get-FirstResourceByType -ResourceGroupName $rg -ResourceType "Microsoft.Insights/components"
        $actionGroupResources = Get-AzResource -ResourceGroupName $rg -ResourceType "Microsoft.Insights/actionGroups" -ErrorAction SilentlyContinue
        $scheduledQueryRules = Get-AzScheduledQueryRule -ResourceGroupName $rg -ErrorAction SilentlyContinue

        if (-not $webAppResource) {
            throw "No App Service web app was found in resource group '$rg'."
        }

        $webApp = Get-AzWebApp -ResourceGroupName $rg -Name $webAppResource.Name -ErrorAction Stop

        $appSettings = @{}
        foreach ($setting in $webApp.SiteConfig.AppSettings) {
            if ($null -ne $setting.Name) {
                $appSettings[$setting.Name] = $setting.Value
            }
        }

        $identityEnabled = ($null -ne $webApp.Identity -and [string]::IsNullOrWhiteSpace($webApp.Identity.PrincipalId) -eq $false)
        $httpsOnlyEnabled = [bool]$webApp.HttpsOnly
        $runningState = $webApp.State -eq "Running"
        $observabilityPresent = ($null -ne $workspaceResource) -and ($null -ne $appInsightsResource)

        $appInsightsLinked = $false
        if ($appSettings.ContainsKey("APPLICATIONINSIGHTS_CONNECTION_STRING") -and -not [string]::IsNullOrWhiteSpace($appSettings["APPLICATIONINSIGHTS_CONNECTION_STRING"])) {
            $appInsightsLinked = $true
        }
        elseif ($appSettings.ContainsKey("APPINSIGHTS_INSTRUMENTATIONKEY") -and -not [string]::IsNullOrWhiteSpace($appSettings["APPINSIGHTS_INSTRUMENTATIONKEY"])) {
            $appInsightsLinked = $true
        }

        $actionGroupCount = @($actionGroupResources).Count
        $scheduledRuleCount = @($scheduledQueryRules).Count
        $alertingPresent = ($actionGroupCount -ge 1) -or ($scheduledRuleCount -ge 1)

        $requestMetricHealthy = $false
        $startTime = (Get-Date).ToUniversalTime().AddHours(-1)
        $endTime = (Get-Date).ToUniversalTime()

        try {
            $recentRequests = Get-AzMetric -ResourceId $webAppResource.ResourceId -MetricName "Requests" -TimeGrain 00:05:00 -StartTime $startTime -EndTime $endTime -AggregationType Total -ErrorAction Stop
            $metricTotal = 0
            foreach ($metric in @($recentRequests)) {
                foreach ($series in @($metric.Timeseries)) {
                    foreach ($point in @($series.Data)) {
                        if ($null -ne $point.Total) {
                            $metricTotal += [double]$point.Total
                        }
                    }
                }
            }
            if ($metricTotal -gt 0) {
                $requestMetricHealthy = $true
            }
        }
        catch {
            $requestMetricHealthy = $false
        }

        if ($runningState -and $httpsOnlyEnabled -and $identityEnabled -and $observabilityPresent -and $appInsightsLinked -and $alertingPresent -and $requestMetricHealthy) {
            $found = $true
            $message = @{
                Status  = "Succeeded"
                Message = "Retail checkout service is restored in RG '$rg': web app '$($webApp.Name)' is running with HTTPS-only enabled and a managed identity, Application Insights and Log Analytics are present, alerting artifacts exist, and the Requests metric shows recent traffic in the last hour."
            } | ConvertTo-Json
        }
        else {
            $missingChecks = @()
            if (-not $runningState) { $missingChecks += "web app is not running" }
            if (-not $httpsOnlyEnabled) { $missingChecks += "HTTPS-only is not enabled" }
            if (-not $identityEnabled) { $missingChecks += "managed identity is not enabled" }
            if (-not $observabilityPresent) { $missingChecks += "Application Insights and/or Log Analytics workspace is missing" }
            if (-not $appInsightsLinked) { $missingChecks += "Application Insights app setting is missing from the web app" }
            if (-not $alertingPresent) { $missingChecks += "no action group or scheduled query alert rule was found" }
            if (-not $requestMetricHealthy) { $missingChecks += "no recent Requests metric data was found for the web app" }

            $message = @{
                Status  = "Failed"
                Message = "Validation failed for restored checkout service in RG '$rg'. Remaining issues: $($missingChecks -join '; ')."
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
        Message = "Restored checkout service and observability artifacts were not fully verified in RG '$rg' after 3 attempts."
    } | ConvertTo-Json
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
        StatusCode = [HttpStatusCode]::OK
        Body       = $message
    })
}
