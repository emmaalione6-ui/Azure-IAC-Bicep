param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("eastus", "westeurope")]
    [string]$Region,
    
    [Parameter(Mandatory=$false)]
    [string]$Environment = "dev",
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "rg-iac-bicep-$Environment",
    
    [Parameter(Mandatory=$false)]
    [string]$DeploymentName = "deploy-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Azure Infrastructure as Code Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate Bicep file exists
if (-not (Test-Path ".\main.bicep")) {
    Write-Host "Error: main.bicep not found in current directory" -ForegroundColor Red
    exit 1
}

Write-Host "[*] Deployment Configuration:" -ForegroundColor Yellow
Write-Host "  Region:           $Region"
Write-Host "  Environment:      $Environment"
Write-Host "  Resource Group:   $ResourceGroupName"
Write-Host "  Deployment Name:  $DeploymentName"
Write-Host ""

try {
    # Validate Azure CLI is installed
    Write-Host "[*] Validating Azure CLI..." -ForegroundColor Cyan
    $azCheck = (Get-Command az -ErrorAction SilentlyContinue)
    if ($null -eq $azCheck) {
        throw "Azure CLI is not installed or not in PATH"
    }
    Write-Host "[OK] Azure CLI found" -ForegroundColor Green
    Write-Host ""

    # Check Azure login status
    Write-Host "[*] Checking Azure authentication..." -ForegroundColor Cyan
    $account = az account show 2>$null | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Not logged in to Azure" -ForegroundColor Red
        Write-Host "Run: az login" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "[OK] Authenticated as: $($account.user.name)" -ForegroundColor Green
    Write-Host ""

    # Create or update resource group
    Write-Host "[*] Creating/Updating Resource Group..." -ForegroundColor Cyan
    az group create `
        --name $ResourceGroupName `
        --location $Region `
        --output none
    Write-Host "[OK] Resource Group ready: $ResourceGroupName" -ForegroundColor Green
    Write-Host ""

    # Validate Bicep template
    Write-Host "[*] Validating Bicep template..." -ForegroundColor Cyan
    az deployment group validate `
        --resource-group $ResourceGroupName `
        --template-file main.bicep `
        --parameters parameters.json location=$Region environmentName=$Environment `
        --output none
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Template validation passed" -ForegroundColor Green
    } else {
        throw "Template validation failed"
    }
    Write-Host ""

    # Deploy infrastructure
    Write-Host "[*] Deploying infrastructure to $Region..." -ForegroundColor Cyan
    Write-Host "   (This may take 2-5 minutes)" -ForegroundColor Gray
    Write-Host ""

    $deployment = az deployment group create `
        --name $DeploymentName `
        --resource-group $ResourceGroupName `
        --template-file main.bicep `
        --parameters parameters.json location=$Region environmentName=$Environment `
        --output json | ConvertFrom-Json

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Deployment completed successfully!" -ForegroundColor Green
        Write-Host ""
        
        # Display outputs
        Write-Host "[*] Deployment Outputs:" -ForegroundColor Yellow
        $outputs = $deployment.properties.outputs
        foreach ($key in $outputs.PSObject.Properties.Name) {
            $value = $outputs.$key.value
            Write-Host "  $key : $value"
        }
        Write-Host ""
        
        Write-Host "[*] Resources Created in ${Region}:" -ForegroundColor Yellow
        az resource list --resource-group $ResourceGroupName --output table
        Write-Host ""
        
        Write-Host "[OK] Deployment complete!" -ForegroundColor Green
        Write-Host "[*] Resource Group: $ResourceGroupName" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "[*] To delete resources, run:" -ForegroundColor Yellow
        Write-Host "   az group delete --name $ResourceGroupName --yes" -ForegroundColor White
    } else {
        throw "Deployment failed"
    }
}
catch {
    Write-Host ""
    Write-Host "[ERROR] Error: $_" -ForegroundColor Red
    exit 1
}
