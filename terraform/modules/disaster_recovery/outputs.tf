output "recovery_vault_id" {
  description = "Recovery Services Vault ID."
  value       = azurerm_recovery_services_vault.rsv.id
}

output "recovery_vault_name" {
  description = "Recovery Services Vault Name."
  value       = azurerm_recovery_services_vault.rsv.name
}

output "backup_policy_id" {
  description = "VM Backup Policy ID."
  value       = azurerm_backup_policy_vm.policy.id
}

output "dr_resource_group_name" {
  description = "Disaster Recovery Target Resource Group Name."
  value       = azurerm_resource_group.dr_rg.name
}

output "dr_vnet_id" {
  description = "Disaster Recovery Target VNet ID."
  value       = azurerm_virtual_network.dr_vnet.id
}

output "dr_subnet_id" {
  description = "Disaster Recovery Target Subnet ID."
  value       = azurerm_subnet.dr_subnet.id
}

output "asr_cache_storage_id" {
  description = "ASR Cache Storage Account ID."
  value       = azurerm_storage_account.asr_cache.id
}
