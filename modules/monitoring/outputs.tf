output "workspace_id" {
  description = "ID of Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "workspace_name" {
  description = "Name of Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.name
}

output "workspace_customer_id" {
  description = "Customer ID of Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.workspace_id
}

output "app_insights_id" {
  description = "ID of Application Insights"
  value       = var.enable_app_insights ? azurerm_application_insights.main[0].id : null
}

output "app_insights_instrumentation_key" {
  description = "Instrumentation key for Application Insights"
  value       = var.enable_app_insights ? azurerm_application_insights.main[0].instrumentation_key : null
  sensitive   = true
}
