# AKS Terraform Project

## Project: Azure Kubernetes Service with Node Pools

This project provisions a production-ready AKS cluster with:
- **Resource Group** with tags
- **Virtual Network** with subnets
- **AKS Cluster** with system node pool
- **User Node Pool** for workloads
- **Container Registry** for images
- **Monitoring** with Log Analytics
- **RBAC** with Azure AD integration
- **Network Policy** for pod security

## Prerequisites

### 1. Install Azure CLI
```powershell
# Download from: https://aka.ms/installazurecliwindows
# Or use winget:
winget install Microsoft.AzureCLI
```

### 2. Install Terraform
```powershell
# Download from: https://developer.hashicorp.com/terraform/downloads
# Or use chocolatey:
choco install terraform
```

### 3. Login to Azure
```bash
az login
az account set --subscription "your-subscription-id"
```

### 4. Create Service Principal (for Terraform)
```bash
az ad sp create-for-rbac \
  --name "terraform-aks-sp" \
  --role Contributor \
  --scopes /subscriptions/YOUR_SUBSCRIPTION_ID
```

Store the output:
- appId = client_id
- password = client_secret
- tenant = tenant_id

## Project Structure

```
aks-terraform-project/
├── main.tf              # Main configuration
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── providers.tf         # Provider configuration
├── terraform.tfvars     # Variable values (gitignored)
├── modules/
│   ├── networking/      # VNet and subnets
│   ├── aks/             # AKS cluster
│   ├── acr/             # Container Registry
│   └── monitoring/      # Log Analytics
└── README.md            # This file
```

## Quick Start

### 1. Initialize Terraform
```bash
cd aks-terraform-project
terraform init
```

### 2. Plan the deployment
```bash
terraform plan -out=tfplan
```

### 3. Apply the configuration
```bash
terraform apply tfplan
```

### 4. Configure kubectl
```bash
az aks get-credentials \
  --resource-group $(terraform output -raw resource_group_name) \
  --name $(terraform output -raw cluster_name)
```

### 5. Verify cluster
```bash
kubectl get nodes
kubectl get pods --all-namespaces
```

## Destroy Resources
```bash
terraform destroy
```

## Configuration

Edit `terraform.tfvars` to customize:

```hcl
resource_group_name = "my-aks-rg"
location            = "eastus"
cluster_name        = "my-aks-cluster"
kubernetes_version  = "1.28"
node_count          = 3
vm_size             = "Standard_D2s_v3"
```

## What Gets Created

| Resource | Purpose |
|----------|---------|
| Resource Group | Logical container |
| Virtual Network | Network isolation |
| AKS Cluster | Kubernetes control plane |
| System Node Pool | Core kube-system pods |
| User Node Pool | Application workloads |
| Container Registry | Private Docker registry |
| Log Analytics | Monitoring and logging |
| Managed Identity | Secure auth to Azure |

## Next Steps

After deployment:
1. Deploy a sample app: `kubectl apply -f sample-app.yaml`
2. Set up CI/CD pipeline
3. Configure ingress controller
4. Enable cluster autoscaling

## Learning Resources

- [AKS Documentation](https://docs.microsoft.com/azure/aks/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Kubernetes Basics](https://kubernetes.io/docs/tutorials/kubernetes-basics/)

## Cost Estimate (Monthly)

| Component | Cost |
|-----------|------|
| AKS Control Plane | Free |
| 3x Standard_D2s_v3 nodes | ~$140 |
| Load Balancer | ~$20 |
| Container Registry | ~$5 |
| Log Analytics | ~$20 |
| **Total** | **~$185/month** |

**Note:** Costs vary by region and usage. Use `terraform plan` to preview before deploying.

## Troubleshooting

### Error: "Principal does not exist"
**Fix:** Recreate service principal or use managed identity

### Error: "Quota exceeded"
**Fix:** Request quota increase in Azure portal

### Error: "Subnet conflict"
**Fix:** Change address space in variables

---

**Created:** June 11, 2026  
**Purpose:** Learn Terraform + Azure + Kubernetes for Microsoft roles
