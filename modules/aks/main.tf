# ==========================================
# AKS Cluster Module - Simplified for Azure Provider 3.x
# ==========================================

# ==========================================
# AKS Cluster
# ==========================================

resource "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version
  sku_tier            = var.sku_tier

  # Default node pool (system pool)
  default_node_pool {
    name            = "system"
    node_count      = var.system_node_count
    vm_size         = var.system_vm_size
    os_disk_size_gb = var.system_os_disk_size_gb
    os_disk_type    = "Managed"
    type            = "VirtualMachineScaleSets"
    vnet_subnet_id  = var.subnet_id

    # Node labels
    node_labels = {
      "node-type"   = "system"
      "environment" = var.environment
    }

    # Autoscaling
    min_count = var.enable_auto_scaling ? var.auto_scaling_min_count : null
    max_count = var.enable_auto_scaling ? var.auto_scaling_max_count : null

    tags = merge(var.tags, {
      "node-pool" = "system"
    })
  }

  # Network configuration
  network_profile {
    network_plugin    = "azure"
    network_policy    = var.enable_network_policy ? "calico" : null
    load_balancer_sku = "standard"
    outbound_type     = "loadBalancer"
    service_cidr      = "10.1.0.0/16"
    dns_service_ip    = "10.1.0.10"
  }

  # Identity
  identity {
    type = "SystemAssigned"
  }

  # Storage profile
  storage_profile {
    blob_driver_enabled         = true
    disk_driver_enabled         = true
    file_driver_enabled         = true
    snapshot_controller_enabled = true
  }

  tags = var.tags
}

# ==========================================
# User Node Pool
# ==========================================

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  count                 = var.enable_user_pool ? 1 : 0
  name                  = "user"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = var.user_vm_size
  node_count            = var.enable_auto_scaling ? null : var.user_node_count
  os_disk_size_gb       = var.user_os_disk_size_gb
  os_disk_type          = "Managed"
  os_type               = "Linux"
  vnet_subnet_id        = var.subnet_id

  node_labels = {
    "node-type"   = "user"
    "workload"    = "general"
    "environment" = var.environment
  }

  min_count = var.enable_auto_scaling ? var.user_auto_scaling_min : null
  max_count = var.enable_auto_scaling ? var.user_auto_scaling_max : null

  priority = var.use_spot_instances ? "Spot" : "Regular"

  tags = merge(var.tags, {
    "node-pool" = "user"
  })
}
