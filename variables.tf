# ==========================================
# General Variables
# ==========================================

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "aks-terraform-rg"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
  default     = "venugopal.prakash"
}

# ==========================================
# Networking Variables
# ==========================================

variable "vnet_address_space" {
  description = "Address space for Virtual Network"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_address_prefix" {
  description = "Address prefix for AKS subnet"
  type        = string
  default     = "10.0.1.0/24"
}

# ==========================================
# AKS Cluster Variables
# ==========================================

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-terraform-cluster"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.29.2"
}

variable "dns_prefix" {
  description = "DNS prefix for AKS API server"
  type        = string
  default     = "akstf"
}

# ==========================================
# System Node Pool Variables
# ==========================================

variable "system_node_count" {
  description = "Number of nodes in system pool"
  type        = number
  default     = 2
}

variable "system_vm_size" {
  description = "VM size for system nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "system_os_disk_size_gb" {
  description = "OS disk size in GB for system nodes"
  type        = number
  default     = 30
}

# ==========================================
# User Node Pool Variables
# ==========================================

variable "enable_user_pool" {
  description = "Enable user node pool for workloads"
  type        = bool
  default     = true
}

variable "user_node_count" {
  description = "Number of nodes in user pool"
  type        = number
  default     = 2
}

variable "user_vm_size" {
  description = "VM size for user nodes"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "user_os_disk_size_gb" {
  description = "OS disk size in GB for user nodes"
  type        = number
  default     = 50
}

# ==========================================
# Scaling Variables
# ==========================================

variable "enable_auto_scaling" {
  description = "Enable cluster autoscaler"
  type        = bool
  default     = true
}

variable "auto_scaling_min_count" {
  description = "Minimum node count for autoscaler"
  type        = number
  default     = 2
}

variable "auto_scaling_max_count" {
  description = "Maximum node count for autoscaler"
  type        = number
  default     = 5
}

# ==========================================
# Feature Flags
# ==========================================

variable "enable_monitoring" {
  description = "Enable Azure Monitor and Log Analytics"
  type        = bool
  default     = true
}

variable "enable_acr" {
  description = "Enable Azure Container Registry"
  type        = bool
  default     = true
}

variable "enable_network_policy" {
  description = "Enable Calico network policy"
  type        = bool
  default     = true
}

variable "enable_azure_ad" {
  description = "Enable Azure AD integration for RBAC"
  type        = bool
  default     = false
}

variable "enable_ingress" {
  description = "Enable NGINX ingress controller"
  type        = bool
  default     = false
}

# ==========================================
# Tags
# ==========================================

variable "additional_tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
