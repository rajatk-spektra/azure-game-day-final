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
        [string]$MetricName,
        [Parameter(Mandatory = $true)]
        [string]$Aggregation
    )

    $metric = Get-AzMetric -ResourceId $ResourceId -MetricName $MetricName -TimeGrain 00:05:00 -StartTime (Get-Date).AddHours(-1) -DetailedOutput -ErrorAction Stop
    $points = @($metric.Data | Where-Object { $_.$Aggregation -ne $null })

    if ($points.Count -gt 0) {
        return ($points | Sort-Object TimeStamp -Descending | Select-Object -First 1).$Aggregation
    }

    return $null
}

do {
    $count = $count + 1
    try {
        Set-AzContext -Subscription $sub -ErrorAction Stop

        $webApp = Get-AzWebApp -ResourceGroupName $rg -ErrorAction Stop | Where-Object { $_.Kind -match 'app' } | Select-Object -First 1
        if (-not $webApp) {
            throw "No App Service web app was found in resource group '$rg'."
        }

        $sqlServer = Get-AzSqlServer -ResourceGroupName $rg -ErrorAction Stop | Select-Object -First 1
        $sqlDatabase = $null
        if ($sqlServer) {
            $sqlDatabase = Get-AzSqlDatabase -ResourceGroupName $rg -ServerName $sqlServer.ServerName -ErrorAction Stop |
                Where-Object { $_.DatabaseName -ne 'master' } |
                Select-Object -First 1
        }

        $appInsights = Get-AzApplicationInsights -ResourceGroupName $rg -ErrorAction SilentlyContinue | Select-Object -First 1

        $http5xx = Get-LatestMetricValue -ResourceId $webApp.Id -MetricName 'Http5xx' -Aggregation 'Total'
        $responseTime = Get-LatestMetricValue -ResourceId $webApp.Id -MetricName 'HttpResponseTime' -Aggregation 'Average'

        $dependencyFailures = $null
        if ($appInsights) {
            $dependencyFailures = Get-LatestMetricValue -ResourceId $appInsights.Id -MetricName 'dependencies/failed' -Aggregation 'Total'
        }

        $webAppWithIdentity = Get-AzWebApp -ResourceGroupName $rg -Name $webApp.Name -ErrorAction Stop
        $hasIdentity = $webAppWithIdentity.IdentityPrincipalId -ne $null

        if ($sqlDatabase -and $hasIdentity -and (($http5xx -eq $null) -or ($http5xx -eq 0)) -and (($dependencyFailures -eq $null) -or ($dependencyFailures -eq 0))) {
            $found = $true
            $responseSeconds = if ($responseTime -ne $null) { [math]::Round([double]$responseTime, 2) } else { 'n/a' }
            $message = @{
                Status  = "Succeeded"
                Message = "App Service '$($webApp.Name)' in RG '$rg' shows healthy application-to-SQL recovery. SQL database '$($sqlDatabase.DatabaseName)' on server '$($sqlServer.ServerName)' is present, managed identity is enabled, latest Http5xx metric is '$http5xx', latest failed dependency metric is '$dependencyFailures', and latest average response time is '$responseSeconds' seconds."
            } | ConvertTo-Json
        } else {
            $message = @{
                Status  = "Failed"
                Message = "Application-to-SQL health is not yet validated in RG '$rg'. Web app '$($webApp.Name)' was found, but one or more checks failed: SQL database present='$([bool]$sqlDatabase)', managed identity enabled='$hasIdentity', Http5xx='$http5xx', failed dependencies='$dependencyFailures', response time='$responseTime'."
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
        Message = "Application-to-SQL connectivity and healthy dependency state not found in RG '$rg' after 3 attempts."
    } | ConvertTo-Json
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
        StatusCode = [HttpStatusCode]::OK
        Body       = $message
    })
}
