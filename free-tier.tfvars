# ==========================================
# AKS Terraform - FREE TIER Configuration
# ==========================================

# General
resource_group_name = "aks-free-tier"
location            = "eastus"
environment         = "dev"
owner               = "venugopal.prakash"

# Networking
vnet_address_space       = "10.0.0.0/16"
subnet_address_prefix    = "10.0.1.0/24"

# AKS Cluster
cluster_name        = "aks-free-cluster"
kubernetes_version  = "1.29.2"
dns_prefix          = "aksfree"

# System Node Pool
system_node_count       = 1
system_vm_size          = "Standard_D2s_v7"
system_os_disk_size_gb  = 30

# User Node Pool
enable_user_pool        = false
user_node_count         = 0
user_vm_size            = "Standard_D2s_v7"
user_os_disk_size_gb    = 30

# Auto-scaling
enable_auto_scaling      = false
auto_scaling_min_count   = 1
auto_scaling_max_count   = 1

# Features
enable_monitoring       = false
enable_acr              = false
enable_network_policy   = false
enable_azure_ad         = false
enable_ingress          = false

# Tags
additional_tags = {
  Department  = "Learning"
  CostCenter  = "Free-Tier"
  Purpose     = "Terraform-Practice"
}
