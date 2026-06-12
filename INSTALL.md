# AKS Terraform - Quick Install Guide

## Step 1: Install Tools (Run in PowerShell as Administrator)

```powershell
# Install Azure CLI
winget install Microsoft.AzureCLI

# Install Terraform
winget install Hashicorp.Terraform

# Restart PowerShell after installation
```

## Step 2: Login to Azure

```powershell
# Login to Azure (opens browser)
az login

# Verify login
az account show --output table
```

## Step 3: Navigate to Project

```powershell
# Go to project directory
cd "F:\OpenClaw\.openclaw\workspace\aks-terraform-project"
```

## Step 4: Deploy

```powershell
# Run deployment script
.\DEPLOY.ps1
```

## Or Manual Steps:

```powershell
# 1. Copy free tier config
Copy-Item free-tier.tfvars terraform.tfvars

# 2. Initialize Terraform
terraform init

# 3. Plan deployment
terraform plan -var-file="terraform.tfvars" -out="tfplan"

# 4. Deploy
terraform apply tfplan

# 5. Configure kubectl
az aks get-credentials --resource-group aks-free-tier --name aks-free-cluster

# 6. Verify
kubectl get nodes
kubectl get pods --all-namespaces
```

## Step 5: When Done - Destroy Everything

```powershell
# Delete all resources (stops billing)
terraform destroy -var-file="terraform.tfvars"
```

## What's Deployed

| Resource | Cost | Notes |
|----------|------|-------|
| AKS Control Plane | $0 | Always free |
| System Node (B2s) | ~$30/mo | Covered by $200 credit |
| 30GB Disk | ~$2/mo | Minimal |
| **Total** | **~$32/mo** | **$200 lasts 6+ months** |

## Verify No Extra Charges

```powershell
# Check what's running
az resource list --output table

# Check monthly cost
az consumption usage list --start-date 2026-06-01 --end-date 2026-06-30 --output table
```

## Need Help?

- Azure Portal: https://portal.azure.com
- AKS Docs: https://docs.microsoft.com/azure/aks
- Terraform Azure: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs
