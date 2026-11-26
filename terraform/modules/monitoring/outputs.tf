output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace Resource ID."
  value       = azurerm_log_analytics_workspace.law.id
}

output "log_analytics_workspace_workspace_id" {
  description = "Log Analytics Workspace GUID."
  value       = azurerm_log_analytics_workspace.law.workspace_id
}

output "application_insights_id" {
  description = "Application Insights Resource ID."
  value       = azurerm_application_insights.appinsights.id
}

output "application_insights_connection_string" {
  description = "Application Insights Connection String."
  value       = azurerm_application_insights.appinsights.connection_string
  sensitive   = true
}

output "action_group_id" {
  description = "Action Group Resource ID."
  value       = azurerm_monitor_action_group.action_group.id
}

