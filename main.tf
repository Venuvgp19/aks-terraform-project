# ==========================================
# AKS Terraform - Complete Free Tier Deployment
# ==========================================

terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

# Random suffix for unique resource names
resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  
  tags = {
    Environment = var.environment
    Project     = "AKS-Terraform"
    Owner       = var.owner
    ManagedBy   = "Terraform"
  }
}

# ==========================================
# Networking Module
# ==========================================
module "networking" {
  source = "./modules/networking"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  vnet_name           = "${var.cluster_name}-vnet"
  address_space       = var.vnet_address_space
  aks_subnet_prefix   = var.subnet_address_prefix
  pod_subnet_prefix   = "10.0.2.0/24"
  service_subnet_prefix = "10.0.3.0/24"
  enable_nat_gateway  = false
  allowed_ssh_ips     = []
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# ==========================================
# AKS Module
# ==========================================
module "aks" {
  source = "./modules/aks"

  resource_group_name     = azurerm_resource_group.main.name
  location                = azurerm_resource_group.main.location
  cluster_name            = var.cluster_name
  dns_prefix              = var.dns_prefix
  kubernetes_version      = var.kubernetes_version
  environment             = var.environment
  subnet_id               = module.networking.subnet_id
  vnet_id                 = module.networking.vnet_id
  system_node_count       = var.system_node_count
  system_vm_size          = var.system_vm_size
  system_os_disk_size_gb  = var.system_os_disk_size_gb
  enable_user_pool        = var.enable_user_pool
  user_node_count         = var.user_node_count
  user_vm_size            = var.user_vm_size
  user_os_disk_size_gb    = var.user_os_disk_size_gb
  enable_auto_scaling     = var.enable_auto_scaling
  auto_scaling_min_count  = var.auto_scaling_min_count
  auto_scaling_max_count  = var.auto_scaling_max_count
  user_auto_scaling_min   = var.auto_scaling_min_count
  user_auto_scaling_max   = var.auto_scaling_max_count
  enable_network_policy   = var.enable_network_policy
  sku_tier                = "Free"
  use_spot_instances      = false
  enable_alerts           = false
  alert_email             = ""
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  depends_on = [module.networking]
}

# ==========================================
# ACR Module (if enabled)
# ==========================================
module "acr" {
  count  = var.enable_acr ? 1 : 0
  source = "./modules/acr"

  acr_name              = "${var.cluster_name}acr${random_string.suffix.result}"
  resource_group_name   = azurerm_resource_group.main.name
  location              = azurerm_resource_group.main.location
  acr_sku               = "Basic"
  admin_enabled         = false
  aks_principal_id      = module.aks.managed_identity_principal_id
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  depends_on = [module.aks]
}

# ==========================================
# Monitoring Module (if enabled)
# ==========================================
module "monitoring" {
  count  = var.enable_monitoring ? 1 : 0
  source = "./modules/monitoring"

  workspace_name          = "${var.cluster_name}-logs"
  resource_group_name     = azurerm_resource_group.main.name
  location                = azurerm_resource_group.main.location
  sku                     = "PerGB2018"
  retention_days          = 30
  daily_quota_gb          = 5
  enable_app_insights     = true
  enable_container_insights = true
  enable_prometheus       = false
  enable_grafana          = false
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  depends_on = [module.aks]
}
