# Azure Free Tier Deployment Guide

## Quick Start - Zero Cost AKS Cluster

### Step 1: Sign Up for Azure Free Tier

1. Go to [azure.com/free](https://azure.com/free)
2. Sign up with your Microsoft account
3. Verify phone number
4. Add credit card (won't be charged for free services)
5. You get **$200 credit for 30 days** + **12 months of free services**

### Step 2: Install Tools

```powershell
# Install Azure CLI
winget install Microsoft.AzureCLI

# Install Terraform
winget install Hashicorp.Terraform

# Restart PowerShell after installation
```

### Step 3: Login to Azure

```powershell
# Login to Azure
az login

# List subscriptions
az account list --output table

# Set active subscription (use the one with free credits)
az account set --subscription "YOUR-SUBSCRIPTION-ID"
```

### Step 4: Create Service Principal (for Terraform)

```powershell
# Create service principal
az ad sp create-for-rbac `
  --name "terraform-aks-free-tier" `
  --role Contributor `
  --scopes /subscriptions/YOUR-SUBSCRIPTION-ID

# Save these values securely:
# - appId       = client_id
# - password    = client_secret  
# - tenant      = tenant_id
```

### Step 5: Configure Terraform

```powershell
# Copy free tier config
copy free-tier.tfvars terraform.tfvars

# Edit terraform.tfvars and update:
# - location (if East US is not available)
# - owner (your email)
```

### Step 6: Deploy

```powershell
# Navigate to project
cd aks-terraform-project

# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Preview what will be created (NO COST - just preview)
terraform plan -var-file=terraform.tfvars

# Deploy (this creates resources - watch your credits!)
terraform apply -var-file=terraform.tfvars

# Type 'yes' when prompted
```

### Step 7: Connect to Cluster

```powershell
# Get kubectl credentials
az aks get-credentials `
  --resource-group aks-free-tier `
  --name aks-free-cluster `
  --overwrite-existing

# Verify nodes
kubectl get nodes

# Check pods
kubectl get pods --all-namespaces
```

### Step 8: Deploy Sample App (Optional)

```powershell
# Create a test deployment
kubectl create deployment nginx --image=nginx

# Expose it
kubectl expose deployment nginx --port=80 --type=LoadBalancer

# Watch for external IP
kubectl get service nginx --watch

# Clean up
kubectl delete deployment nginx
kubectl delete service nginx
```

---

## Cost Breakdown (Free Tier)

| Component | Free Tier | Monthly Cost |
|-----------|-----------|--------------|
| AKS Control Plane | Always Free | **$0** |
| 1x B2s VM (system) | 750 hrs free | **$0** |
| 32GB Managed Disk | 5GB free + 27GB | ~$2 |
| Load Balancer | Included | **$0** |
| Public IP | Included | **$0** |
| Outbound Data | 5GB free | **$0** |
| **TOTAL** | | **~$2/month** |

**With $200 credit:** You can run this for **~100 months** (8+ years)!

---

## Free Tier Limitations

### What You Get (Always Free)
- AKS control plane
- 750 hours/month of B-series VMs
- 5GB managed disk
- 5GB outbound data

### What Costs Money
- Additional VMs beyond 750 hours
- Premium disks (SSD)
- Load Balancer Standard (Basic is free)
- Public IP Standard
- Log Analytics (disabled in our config)
- Container Registry (disabled - use Docker Hub)

### Limits
- Max 4 vCPU cores (B-series)
- Max 5 public IP addresses
- Max 1 AKS cluster recommended for free tier

---

## Important Warnings

### ⚠️ Spending Limit

Azure Free Tier has a **$0 spending limit** by default. Once your $200 credit runs out:
- Your subscription will be **suspended**
- No charges will be made to your credit card
- You must explicitly upgrade to Pay-As-You-Go to continue

### ⚠️ Resource Cleanup

Always destroy resources when done:

```powershell
# Destroy everything (saves credits)
terraform destroy -var-file=terraform.tfvars

# Or delete the entire resource group
az group delete --name aks-free-tier --yes --no-wait
```

### ⚠️ Quota Limits

If you get quota errors:

```powershell
# Check current usage
az vm list-usage --location eastus --output table

# Request quota increase (takes 1-2 days)
az support tickets create `
  --issue-name "Quota Increase" `
  --severity "Minimal" `
  --subscription-id YOUR-SUBSCRIPTION-ID
```

---

## Troubleshooting

### "Region not available"
```powershell
# Check available regions
az account list-locations --output table

# Use West Europe or Southeast Asia as alternatives
```

### "VM size not available"
```powershell
# List available VM sizes
az vm list-sizes --location eastus --output table

# Filter for B-series (burstable)
az vm list-sizes --location eastus --query "[?contains(name, 'Standard_B')]" --output table
```

### "Authorization failed"
```powershell
# Check login status
az account show

# Re-login if needed
az login
```

### "Terraform provider not found"
```powershell
# Re-initialize
terraform init -upgrade
```

---

## Learning Path

After deploying, practice these:

1. **Day 1:** Deploy nginx, expose via LoadBalancer
2. **Day 2:** Add a second pod, scale deployment
3. **Day 3:** Create a ConfigMap and Secret
4. **Day 4:** Deploy a multi-container pod
5. **Day 5:** Clean up and destroy

Then re-deploy with:
- `enable_user_pool = true`
- `enable_monitoring = true`
- Custom application deployment

---

## Next Steps

Once comfortable with Free Tier:

1. **Enable monitoring** - Set `enable_monitoring = true`
2. **Add Container Registry** - Set `enable_acr = true`
3. **Enable auto-scaling** - Set `enable_auto_scaling = true`
4. **Multiple node pools** - Enable user pool with GPU instances
5. **Production setup** - Switch to Standard_D VMs, enable private cluster

---

## Useful Commands

```powershell
# Check running resources and costs
az resource list --resource-group aks-free-tier --output table

# Monitor credit usage
az consumption usage list --output table

# Get AKS cluster info
az aks show --resource-group aks-free-tier --name aks-free-cluster --output table

# SSH into a node (for debugging)
az aks get-credentials --resource-group aks-free-tier --name aks-free-cluster
kubectl debug node/aks-system-0 -it --image=mcr.microsoft.com/dotnet/runtime-deps:6.0

# View cluster events
kubectl get events --sort-by='.lastTimestamp'
```

---

## Getting Help

- **Azure Free Tier Docs:** [azure.microsoft.com/free](https://azure.microsoft.com/free)
- **AKS Pricing:** [azure.microsoft.com/pricing/details/kubernetes-service](https://azure.microsoft.com/pricing/details/kubernetes-service)
- **Terraform Azure Provider:** [registry.terraform.io/providers/hashicorp/azurerm](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

---

**Created:** June 11, 2026  
**Purpose:** Learn Azure + Terraform + Kubernetes at zero cost