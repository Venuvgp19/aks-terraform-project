variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for AKS"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.29.2"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "subnet_id" {
  description = "ID of the subnet for AKS"
  type        = string
}

variable "vnet_id" {
  description = "ID of the Virtual Network"
  type        = string
}

# System node pool
variable "system_node_count" {
  description = "Initial node count for system pool"
  type        = number
  default     = 2
}

variable "system_vm_size" {
  description = "VM size for system nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "system_os_disk_size_gb" {
  description = "OS disk size in GB"
  type        = number
  default     = 30
}

# User node pool
variable "enable_user_pool" {
  description = "Enable user node pool"
  type        = bool
  default     = true
}

variable "user_node_count" {
  description = "Initial node count for user pool"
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

# Auto-scaling
variable "enable_auto_scaling" {
  description = "Enable cluster autoscaler"
  type        = bool
  default     = true
}

variable "auto_scaling_min_count" {
  description = "Min nodes for system pool"
  type        = number
  default     = 2
}

variable "auto_scaling_max_count" {
  description = "Max nodes for system pool"
  type        = number
  default     = 5
}

variable "user_auto_scaling_min" {
  description = "Min nodes for user pool"
  type        = number
  default     = 2
}

variable "user_auto_scaling_max" {
  description = "Max nodes for user pool"
  type        = number
  default     = 10
}

# Spot instances
variable "use_spot_instances" {
  description = "Use Spot VMs for user pool"
  type        = bool
  default     = false
}

# Network
variable "enable_network_policy" {
  description = "Enable Calico network policy"
  type        = bool
  default     = true
}

# SKU
variable "sku_tier" {
  description = "AKU SKU tier (Free or Standard)"
  type        = string
  default     = "Free"
}

# Alerts
variable "enable_alerts" {
  description = "Enable metric alerts"
  type        = bool
  default     = false
}

variable "alert_email" {
  description = "Email for alerts"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default     = {}
}
