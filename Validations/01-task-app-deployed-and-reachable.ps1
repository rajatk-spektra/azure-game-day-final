using namespace System.Net

# Note: $sub (subscription id) and $DID (deployment id) are injected by the platform.
$rg = "rg-retail-checkout-$DID"
$count = 0
$found = $false

function Test-AppReachability {
    param(
        [string]$Url
    )

    try {
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 30 -Method Get -ErrorAction Stop
        return @{
            Success    = ($response.StatusCode -ge 200 -and $response.StatusCode -lt 400)
            StatusCode = $response.StatusCode
        }
    }
    catch {
        if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
            $statusCode = [int]$_.Exception.Response.StatusCode
            return @{
                Success    = $false
                StatusCode = $statusCode
            }
        }

        return @{
            Success    = $false
            StatusCode = $null
        }
    }
}

do {
    $count = $count + 1
    try {
        Set-AzContext -Subscription $sub -ErrorAction Stop

        $webApp = Get-AzWebApp -ResourceGroupName $rg -ErrorAction Stop | Select-Object -First 1

        if ($null -ne $webApp) {
            $defaultHostName = $webApp.DefaultHostName
            $state = $webApp.State
            $appUrl = "https://$defaultHostName"
            $reachability = Test-AppReachability -Url $appUrl

            if ($state -eq 'Running' -and $reachability.Success) {
                $found = $true
                $message = @{
                    Status  = "Succeeded"
                    Message = "Retail checkout app '$($webApp.Name)' is deployed in RG '$rg', state is '$state', and responded successfully at '$appUrl' with HTTP status code $($reachability.StatusCode)."
                } | ConvertTo-Json
            } else {
                $detail = if ($state -ne 'Running') {
                    "App Service state is '$state'"
                } elseif ($null -ne $reachability.StatusCode) {
                    "URL '$appUrl' returned HTTP status code $($reachability.StatusCode)"
                } else {
                    "URL '$appUrl' did not respond successfully"
                }

                $message = @{
                    Status  = "Failed"
                    Message = "Retail checkout app '$($webApp.Name)' was found in RG '$rg', but validation did not pass. $detail."
                } | ConvertTo-Json
            }
        } else {
            $message = @{
                Status  = "Failed"
                Message = "No App Service was found in RG '$rg'."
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
        Message = "Retail checkout application was not found in RG '$rg' in a reachable running state after 3 attempts."
    } | ConvertTo-Json
    Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{
        StatusCode = [HttpStatusCode]::OK
        Body       = $message
    })
}
