# AKS Terraform Deployment Script
# Run this on your machine with Azure CLI and Terraform installed

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "AKS Free Tier Deployment" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# Check Azure CLI
$azVersion = az --version 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Azure CLI not found. Install with: winget install Microsoft.AzureCLI" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Azure CLI found" -ForegroundColor Green

# Check Terraform
$tfVersion = terraform --version 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Terraform not found. Install with: winget install Hashicorp.Terraform" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Terraform found" -ForegroundColor Green

# Check Azure login
Write-Host ""
Write-Host "Checking Azure login..." -ForegroundColor Yellow
$account = az account show --output json 2>$null | ConvertFrom-Json
if (-not $account) {
    Write-Host "Not logged in. Running az login..." -ForegroundColor Yellow
    az login
}
Write-Host "✓ Logged in as: $($account.user.name)" -ForegroundColor Green
Write-Host "✓ Subscription: $($account.name)" -ForegroundColor Green

# Copy free tier config
Write-Host ""
Write-Host "Setting up free tier configuration..." -ForegroundColor Yellow
if (-not (Test-Path "terraform.tfvars")) {
    Copy-Item "free-tier.tfvars" "terraform.tfvars"
    Write-Host "✓ Created terraform.tfvars from free-tier.tfvars" -ForegroundColor Green
} else {
    Write-Host "✓ terraform.tfvars already exists" -ForegroundColor Green
}

# Initialize Terraform
Write-Host ""
Write-Host "Initializing Terraform..." -ForegroundColor Yellow
terraform init
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Terraform init failed" -ForegroundColor Red
    exit 1
}

# Plan deployment
Write-Host ""
Write-Host "Planning deployment..." -ForegroundColor Yellow
Write-Host "This will show what resources will be created and estimated cost." -ForegroundColor Cyan
terraform plan -var-file="terraform.tfvars" -out="tfplan"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Terraform plan failed" -ForegroundColor Red
    exit 1
}

# Show cost estimate
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "COST ESTIMATE" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "With Free Tier:"
Write-Host "  - AKS Control Plane: $0 (always free)"
Write-Host "  - 1x B2s VM (system): ~$30/month (covered by $200 credit)"
Write-Host "  - 30GB Disk: ~$2/month"
Write-Host "  - Total: ~$2/month after $200 credit runs out"
Write-Host ""
Write-Host "Your $200 credit will last: 100+ months at this usage!"
Write-Host ""

# Confirm deployment
$confirm = Read-Host "Do you want to deploy? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Deployment cancelled. Run 'terraform apply tfplan' later to deploy." -ForegroundColor Yellow
    exit 0
}

# Apply deployment
Write-Host ""
Write-Host "Deploying AKS cluster..." -ForegroundColor Yellow
terraform apply "tfplan"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Deployment failed" -ForegroundColor Red
    exit 1
}

# Get outputs
Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "DEPLOYMENT SUCCESSFUL!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""

$rgName = terraform output -raw resource_group_name
$clusterName = terraform output -raw cluster_name

Write-Host "Resource Group: $rgName"
Write-Host "Cluster Name: $clusterName"
Write-Host ""

# Configure kubectl
Write-Host "Configuring kubectl..." -ForegroundColor Yellow
az aks get-credentials --resource-group $rgName --name $clusterName --overwrite-existing

# Verify
Write-Host ""
Write-Host "Verifying cluster..." -ForegroundColor Yellow
kubectl get nodes
kubectl get pods --all-namespaces

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "SETUP COMPLETE!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Commands to manage:"
Write-Host "  kubectl get nodes          # View nodes"
Write-Host "  kubectl get pods -A        # View all pods"
Write-Host "  terraform destroy          # Delete everything (saves money)"
Write-Host ""
Write-Host "Portal URL: https://portal.azure.com"
Write-Host ""
