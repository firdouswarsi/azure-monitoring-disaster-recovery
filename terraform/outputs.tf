output "primary_resource_group_name" {
  description = "Primary Region Resource Group Name."
  value       = azurerm_resource_group.primary_rg.name
}

output "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace Resource ID."
  value       = module.monitoring.log_analytics_workspace_id
}

output "log_analytics_workspace_workspace_id" {
  description = "Central Log Analytics Workspace GUID."
  value       = module.monitoring.log_analytics_workspace_workspace_id
}

output "application_insights_id" {
  description = "Application Insights Resource ID."
  value       = module.monitoring.application_insights_id
}

output "action_group_id" {
  description = "Azure Monitor Action Group ID."
  value       = module.monitoring.action_group_id
}

output "recovery_vault_name" {
  description = "Recovery Services Vault Name."
  value       = module.disaster_recovery.recovery_vault_name
}

output "dr_resource_group_name" {
  description = "Disaster Recovery Target Resource Group Name."
  value       = module.disaster_recovery.dr_resource_group_name
}

output "dr_vnet_id" {
  description = "Disaster Recovery Target VNet ID."
  value       = module.disaster_recovery.dr_vnet_id
}
