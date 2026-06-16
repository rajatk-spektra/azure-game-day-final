using namespace System.Net

# Note: $sub (subscription id) and $DID (deployment id) are injected by the platform.
$rg = "rg-retail-checkout-$DID"
$count = 0
$found = $false

function Get-LatestMetricValue {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ResourceId,

        [Parameter(Mandatory = $true)]
        [string]$MetricName
    )

    $metric = Get-AzMetric -ResourceId $ResourceId -MetricName $MetricName -StartTime (Get-Date).AddHours(-2) -EndTime (Get-Date) -TimeGrain 00:05:00 -ErrorAction SilentlyContinue
    if ($null -eq $metric -or $null -eq $metric.Data) {
        return $null
    }

    $dataPoints = $metric.Data | Where-Object { $_.TimeStamp -and (($_.Total -ne $null) -or ($_.Average -ne $null) -or ($_.Count -ne $null)) } | Sort-Object TimeStamp -Descending
    if ($dataPoints.Count -eq 0) {
        return $null
    }

    $latest = $dataPoints[0]
    if ($latest.Total -ne $null) { return $latest.Total }
    if ($latest.Average -ne $null) { return $latest.Average }
    if ($latest.Count -ne $null) { return $latest.Count }
    return $null
}

do {
    $count = $count + 1
    try {
        Set-AzContext -Subscription $sub -ErrorAction Stop

        $webApp = Get-AzWebApp -ResourceGroupName $rg -ErrorAction SilentlyContinue | Where-Object { $_.Kind -match 'app' } | Select-Object -First 1
        $appInsights = Get-AzApplicationInsights -ResourceGroupName $rg -ErrorAction SilentlyContinue | Select-Object -First 1
        $workspace = Get-AzOperationalInsightsWorkspace -ResourceGroupName $rg -ErrorAction SilentlyContinue | Select-Object -First 1
        $actionGroups = Get-AzActionGroup -ResourceGroupName $rg -ErrorAction SilentlyContinue
        $metricAlerts = Get-AzMetricAlertRuleV2 -ResourceGroupName $rg -ErrorAction SilentlyContinue

        $workbooks = Get-AzResource -ResourceGroupName $rg -ResourceType 'Microsoft.Insights/workbooks' -ErrorAction SilentlyContinue
        $scheduledQueryRules = Get-AzResource -ResourceGroupName $rg -ResourceType 'Microsoft.Insights/scheduledQueryRules' -ErrorAction SilentlyContinue

        $hasCoreMonitoring = ($null -ne $appInsights) -and ($null -ne $workspace)
        $appInsightsLinkedToWorkspace = $false
        if ($hasCoreMonitoring -and $appInsights.WorkspaceResourceId -and $workspace.ResourceId) {
            $appInsightsLinkedToWorkspace = $appInsights.WorkspaceResourceId -eq $workspace.ResourceId
        }

        $hasOperationalArtifacts = (($null -ne $actionGroups) -and ($actionGroups.Count -ge 1)) -or (($null -ne $metricAlerts) -and ($metricAlerts.Count -ge 1)) -or (($null -ne $scheduledQueryRules) -and ($scheduledQueryRules.Count -ge 1)) -or (($null -ne $workbooks) -and ($workbooks.Count -ge 1))

        $telemetryAvailable = $false
        $telemetryDetail = "No recent metric data was found."
        if ($null -ne $webApp) {
            $requestsMetric = Get-LatestMetricValue -ResourceId $webApp.Id -MetricName 'Requests'
            $http5xxMetric = Get-LatestMetricValue -ResourceId $webApp.Id -MetricName 'Http5xx'
            $responseTimeMetric = Get-LatestMetricValue -ResourceId $webApp.Id -MetricName 'AverageResponseTime'

            if (($requestsMetric -ne $null) -or ($http5xxMetric -ne $null) -or ($responseTimeMetric -ne $null)) {
                $telemetryAvailable = $true
                $telemetryDetail = "Recent web app metrics found"
                if ($requestsMetric -ne $null) {
                    $telemetryDetail = $telemetryDetail + ", Requests=$requestsMetric"
                }
                if ($http5xxMetric -ne $null) {
                    $telemetryDetail = $telemetryDetail + ", Http5xx=$http5xxMetric"
                }
                if ($responseTimeMetric -ne $null) {
                    $roundedResponse = [Math]::Round([double]$responseTimeMetric, 2)
                    $telemetryDetail = $telemetryDetail + ", AverageResponseTime=$roundedResponse"
                }
                $telemetryDetail = $telemetryDetail + "."
            }
        }

        if ($hasCoreMonitoring -and $appInsightsLinkedToWorkspace -and $hasOperationalArtifacts -and $telemetryAvailable) {
            $found = $true
            $message = @{
                Status  = "Succeeded"
                Message = "Monitoring validation passed in RG '$rg'. Application Insights '$($appInsights.Name)' is linked to Log Analytics workspace '$($workspace.Name)'. Operational artifacts detected: ActionGroups=$(@($actionGroups).Count), MetricAlerts=$(@($metricAlerts).Count), ScheduledQueryRules=$(@($scheduledQueryRules).Count), Workbooks=$(@($workbooks).Count). $telemetryDetail"
            } | ConvertTo-Json
        } else {
            $message = @{
                Status  = "Failed"
                Message = "Monitoring validation failed in RG '$rg'. WebAppFound=$([bool]($null -ne $webApp)); AppInsightsFound=$([bool]($null -ne $appInsights)); WorkspaceFound=$([bool]($null -ne $workspace)); AppInsightsLinkedToWorkspace=$appInsightsLinkedToWorkspace; OperationalArtifactsPresent=$hasOperationalArtifacts; TelemetryAvailable=$telemetryAvailable. ActionGroups=$(@($actionGroups).Count); MetricAlerts=$(@($metricAlerts).Count); ScheduledQueryRules=$(@($scheduledQueryRules).Count); Workbooks=$(@($workbooks).Count). $telemetryDetail"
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
        Message = "Monitoring artifacts and telemetry were not validated in RG '$rg' after 3 attempts."
    } | ConvertTo-Json
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
        StatusCode = [HttpStatusCode]::OK
        Body       = $message
    })
}
