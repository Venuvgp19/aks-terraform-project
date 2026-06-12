output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "vnet_address_space" {
  description = "Address space of the VNet"
  value       = azurerm_virtual_network.main.address_space
}

output "subnet_id" {
  description = "ID of the AKS subnet"
  value       = azurerm_subnet.aks.id
}

output "subnet_name" {
  description = "Name of the AKS subnet"
  value       = azurerm_subnet.aks.name
}

output "subnet_address_prefix" {
  description = "Address prefix of AKS subnet"
  value       = azurerm_subnet.aks.address_prefixes[0]
}

output "pod_subnet_id" {
  description = "ID of the pod subnet"
  value       = azurerm_subnet.pods.id
}

output "service_subnet_id" {
  description = "ID of the service subnet"
  value       = azurerm_subnet.services.id
}

output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.aks.id
}

output "route_table_id" {
  description = "ID of the Route Table"
  value       = azurerm_route_table.aks.id
}
