Param(
    [Parameter(Mandatory = $false)]
    [string]$AzureUserName,

    [Parameter(Mandatory = $false)]
    [string]$AzurePassword,

    [Parameter(Mandatory = $false)]
    [string]$AzureTenantID,

    [Parameter(Mandatory = $false)]
    [string]$AzureSubscriptionID,

    [Parameter(Mandatory = $false)]
    [string]$ODLID,

    [Parameter(Mandatory = $false)]
    [string]$InstallCloudLabsShadow,

    [Parameter(Mandatory = $false)]
    [string]$DeploymentID,

    [Parameter(Mandatory = $false)]
    [string]$vmAdminUsername,

    [Parameter(Mandatory = $false)]
    [string]$vmAdminPassword,

    [Parameter(Mandatory = $false)]
    [string]$trainerUserName,

    [Parameter(Mandatory = $false)]
    [string]$trainerUserPassword
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

Start-Transcript -Path 'C:\WindowsAzure\Logs\CloudLabsCustomScriptExtension.txt' -Append

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $labFilesRoot = 'C:\LabFiles'
    $publicDesktop = 'C:\Users\Public\Desktop'
    $commonBaseUri = 'https://experienceazure.blob.core.windows.net/templates/cloudlabs-common'
    $tempRoot = 'C:\Packages\CloudLabs'
    $shadowUri = 'https://experienceazure.blob.core.windows.net/templates/cloudlabs-common/CloudLabsShadow.zip'

    New-Item -ItemType Directory -Path $labFilesRoot -Force | Out-Null
    New-Item -ItemType Directory -Path $publicDesktop -Force | Out-Null
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

    function Write-Log {
        param([string]$Message)
        Write-Host ("[{0}] {1}" -f (Get-Date -Format 'u'), $Message)
    }

    function Invoke-FileDownload {
        param(
            [Parameter(Mandatory = $true)][string]$Uri,
            [Parameter(Mandatory = $true)][string]$OutFile
        )

        Write-Log "Downloading $Uri to $OutFile"
        Invoke-WebRequest -Uri $Uri -OutFile $OutFile -UseBasicParsing
    }

    function CreateCredFile {
        Write-Log 'Preparing Azure credential helper files.'

        $azureCredsTxt = Join-Path $tempRoot 'AzureCreds.txt'
        $azureCredsPs1 = Join-Path $tempRoot 'AzureCreds.ps1'

        Invoke-FileDownload -Uri "$commonBaseUri/AzureCreds.txt" -OutFile $azureCredsTxt
        Invoke-FileDownload -Uri "$commonBaseUri/AzureCreds.ps1" -OutFile $azureCredsPs1

        $txtContent = Get-Content -Path $azureCredsTxt -Raw
        $txtContent = $txtContent.Replace('AzureUserNameValue', $AzureUserName)
        $txtContent = $txtContent.Replace('AzurePasswordValue', $AzurePassword)
        $txtContent = $txtContent.Replace('AzureTenantIDValue', $AzureTenantID)
        $txtContent = $txtContent.Replace('AzureSubscriptionIDValue', $AzureSubscriptionID)
        $txtContent = $txtContent.Replace('ODLIDValue', $ODLID)
        $txtContent = $txtContent.Replace('DeploymentIDValue', $DeploymentID)
        Set-Content -Path $azureCredsTxt -Value $txtContent -Force

        Copy-Item -Path $azureCredsTxt -Destination (Join-Path $labFilesRoot 'AzureCreds.txt') -Force
        Copy-Item -Path $azureCredsPs1 -Destination (Join-Path $labFilesRoot 'AzureCreds.ps1') -Force
        Copy-Item -Path $azureCredsTxt -Destination (Join-Path $publicDesktop 'AzureCreds.txt') -Force
        Copy-Item -Path $azureCredsPs1 -Destination (Join-Path $publicDesktop 'AzureCreds.ps1') -Force
    }

    function Install-CloudLabsShadow {
        if ([string]::IsNullOrWhiteSpace($InstallCloudLabsShadow) -or $InstallCloudLabsShadow.ToLower() -ne 'true') {
            Write-Log 'CloudLabsShadow installation not requested.'
            return
        }

        Write-Log 'Installing CloudLabsShadow package.'
        $shadowZip = Join-Path $tempRoot 'CloudLabsShadow.zip'
        $shadowPath = 'C:\CloudLabsShadow'

        Invoke-FileDownload -Uri $shadowUri -OutFile $shadowZip
        New-Item -ItemType Directory -Path $shadowPath -Force | Out-Null
        Expand-Archive -Path $shadowZip -DestinationPath $shadowPath -Force
    }

    function Ensure-Chocolatey {
        if (Get-Command choco.exe -ErrorAction SilentlyContinue) {
            Write-Log 'Chocolatey already installed.'
            return
        }

        Write-Log 'Installing Chocolatey.'
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        $env:Path += ';C:\ProgramData\chocolatey\bin'
    }

    function Install-LabTools {
        Write-Log 'Installing lab tools for Azure portal-first operations workflow.'
        Ensure-Chocolatey

        choco feature enable -n allowGlobalConfirmation | Out-Null

        $packages = @(
            'microsoft-edge',
            'googlechrome',
            'azure-cli',
            'powershell-core',
            'vscode',
            'git',
            'notepadplusplus',
            'sql-server-management-studio'
        )

        foreach ($package in $packages) {
            Write-Log "Installing package: $package"
            choco install $package --no-progress
        }

        $codeCmd = 'C:\Program Files\Microsoft VS Code\bin\code.cmd'
        if (Test-Path $codeCmd) {
            Write-Log 'Installing VS Code Azure extensions.'
            & $codeCmd --install-extension ms-azuretools.vscode-azureappservice --force
            & $codeCmd --install-extension ms-vscode.azure-account --force
            & $codeCmd --install-extension ms-azuretools.vscode-bicep --force
        }
    }

    function Initialize-LabContent {
        Write-Log 'Creating stage-specific guidance assets on the Lab VM.'

        $readmePath = Join-Path $labFilesRoot 'Retail-Checkout-GameDay-ReadMe.txt'
        $desktopShortcutPath = Join-Path $publicDesktop 'Retail Checkout Game Day.url'
        $notesPath = Join-Path $labFilesRoot 'Operations-Notes.txt'

        $readme = @"
Azure Game Day - Retail Checkout Incident Lab

This workstation is preconfigured for a portal-first investigation of a degraded checkout application.

Suggested tools on this VM:
- Microsoft Edge / Google Chrome for Azure portal access
- Azure CLI and PowerShell for optional verification
- VS Code and Notepad++ for viewing helper files
- SQL Server Management Studio for optional SQL inspection

Primary learner workflow:
1. Sign in to Azure using the supplied AzureCreds files.
2. Open the Azure portal.
3. Investigate the retail checkout application, Application Insights, Azure Monitor, Key Vault, and App Service configuration.
4. Restore service health and verify successful checkout operations.

Environment focus areas:
- Azure App Service
- Application Insights
- Log Analytics
- Azure SQL Database
- Azure Key Vault
- Managed Identity / RBAC
- Azure Monitor alerts and workbook assets
"@

        $notes = @"
Game Day Incident Brief

Business service: Retail Checkout Web Application
Incident symptoms: Slow checkout, failed transactions, and unhealthy SQL dependency behavior
Likely investigation surfaces:
- App Service Overview and Configuration
- Application Insights Failures, Performance, Live Metrics, and Application Map
- Azure Monitor Alerts / Metrics / Logs
- Key Vault secret access path
- Managed identity and RBAC assignments

Goal:
Recover the application fully using Azure portal actions and validate healthy end-to-end checkout behavior.
"@

        Set-Content -Path $readmePath -Value $readme -Encoding UTF8 -Force
        Set-Content -Path $notesPath -Value $notes -Encoding UTF8 -Force

        $shortcut = @"
[InternetShortcut]
URL=https://portal.azure.com
IconFile=C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe
IconIndex=0
"@
        Set-Content -Path $desktopShortcutPath -Value $shortcut -Encoding ASCII -Force
    }

    function Register-LabValidatorHint {
        Write-Log 'Creating local validation hint file.'

        $validationHint = @"
CloudLabs validation targets for this stage:
- App Service is deployed and reachable
- Monitoring components exist and show telemetry
- Managed identity / RBAC can be remediated in portal
- SQL dependency path can be restored
- Service health can be validated after remediation

Deployment ID: $DeploymentID
ODL ID: $ODLID
Subscription ID: $AzureSubscriptionID
Tenant ID: $AzureTenantID
"@

        Set-Content -Path (Join-Path $labFilesRoot 'Validation-Hints.txt') -Value $validationHint -Encoding UTF8 -Force
    }

    CreateCredFile
    Install-CloudLabsShadow
    Install-LabTools
    Initialize-LabContent
    Register-LabValidatorHint

    Write-Log 'CloudLabs stage 1 bootstrap completed successfully.'
}
catch {
    Write-Error $_.Exception.Message
    throw
}
finally {
    Stop-Transcript | Out-Null
}
