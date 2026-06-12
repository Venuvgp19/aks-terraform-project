# ==========================================
# Resource Group Outputs
# ==========================================

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.main.id
}

output "location" {
  description = "Azure region"
  value       = azurerm_resource_group.main.location
}

# ==========================================
# Networking Outputs
# ==========================================

output "virtual_network_name" {
  description = "Name of the Virtual Network"
  value       = module.networking.vnet_name
}

output "virtual_network_id" {
  description = "ID of the Virtual Network"
  value       = module.networking.vnet_id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = module.networking.subnet_id
}

output "subnet_address_prefix" {
  description = "Address prefix of the AKS subnet"
  value       = module.networking.subnet_address_prefix
}

# ==========================================
# AKS Cluster Outputs
# ==========================================

output "cluster_name" {
  description = "Name of the AKS cluster"
  value       = module.aks.cluster_name
}

output "cluster_id" {
  description = "ID of the AKS cluster"
  value       = module.aks.cluster_id
}

output "cluster_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = module.aks.cluster_fqdn
}

output "kube_config" {
  description = "Raw Kubernetes config"
  value       = module.aks.kube_config
  sensitive   = true
}

output "kube_config_raw" {
  description = "Raw kubeconfig file content"
  value       = module.aks.kube_config_raw
  sensitive   = true
}

output "host" {
  description = "Kubernetes host"
  value       = module.aks.host
  sensitive   = true
}

output "client_certificate" {
  description = "Client certificate for cluster access"
  value       = module.aks.client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Client key for cluster access"
  value       = module.aks.client_key
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Cluster CA certificate"
  value       = module.aks.cluster_ca_certificate
  sensitive   = true
}

# ==========================================
# Node Pool Outputs
# ==========================================

output "system_node_pool_name" {
  description = "Name of the system node pool"
  value       = module.aks.system_node_pool_name
}

output "node_resource_group" {
  description = "Resource group containing AKS nodes"
  value       = module.aks.node_resource_group
}

# ==========================================
# Container Registry Outputs
# ==========================================

output "acr_name" {
  description = "Name of Azure Container Registry"
  value       = var.enable_acr ? module.acr[0].acr_name : null
}

output "acr_login_server" {
  description = "Login server URL for ACR"
  value       = var.enable_acr ? module.acr[0].login_server : null
}

output "acr_id" {
  description = "ID of Azure Container Registry"
  value       = var.enable_acr ? module.acr[0].acr_id : null
}

# ==========================================
# Monitoring Outputs
# ==========================================

output "log_analytics_workspace_id" {
  description = "ID of Log Analytics workspace"
  value       = var.enable_monitoring ? module.monitoring[0].workspace_id : null
}

output "log_analytics_workspace_name" {
  description = "Name of Log Analytics workspace"
  value       = var.enable_monitoring ? module.monitoring[0].workspace_name : null
}

# ==========================================
# Identity Outputs
# ==========================================

output "managed_identity_id" {
  description = "ID of the managed identity"
  value       = module.aks.managed_identity_id
}

output "managed_identity_principal_id" {
  description = "Principal ID of the managed identity"
  value       = module.aks.managed_identity_principal_id
}

# ==========================================
# Commands
# ==========================================

output "configure_kubectl_command" {
  description = "Command to configure kubectl"
  value       = "az aks get-credentials --resource-group ${azurerm_resource_group.main.name} --name ${module.aks.cluster_name} --overwrite-existing"
}

output "validate_nodes_command" {
  description = "Command to validate nodes"
  value       = "kubectl get nodes -o wide"
}

output "validate_pods_command" {
  description = "Command to validate pods"
  value       = "kubectl get pods --all-namespaces"
}

output "destroy_command" {
  description = "Command to destroy resources"
  value       = "terraform destroy -var-file=terraform.tfvars"
}
