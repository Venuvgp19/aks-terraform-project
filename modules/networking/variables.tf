variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
  default     = "aks-vnet"
}

variable "address_space" {
  description = "Address space for VNet"
  type        = string
  default     = "10.0.0.0/16"
}

variable "aks_subnet_prefix" {
  description = "Subnet prefix for AKS nodes"
  type        = string
  default     = "10.0.1.0/24"
}

variable "pod_subnet_prefix" {
  description = "Subnet prefix for pods (Azure CNI)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "service_subnet_prefix" {
  description = "Subnet prefix for services"
  type        = string
  default     = "10.0.3.0/24"
}

variable "enable_nat_gateway" {
  description = "Enable NAT gateway for outbound internet"
  type        = bool
  default     = false
}

variable "allowed_ssh_ips" {
  description = "List of IP addresses allowed for SSH"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
  default     = {}
}
