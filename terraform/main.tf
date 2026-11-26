resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 1. Primary Region Resource Group (East US)
resource "azurerm_resource_group" "primary_rg" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.primary_location
  tags     = var.tags
}

# 2. Module: Central Observability (Azure Monitor, Log Analytics, Alerts)
module "monitoring" {
  source                  = "./modules/monitoring"
  resource_group_name     = azurerm_resource_group.primary_rg.name
  location                = azurerm_resource_group.primary_rg.location
  workspace_name          = "law-${var.project_name}-${var.environment}"
  app_insights_name       = "appi-${var.project_name}-${var.environment}"
  action_group_name       = "ag-devops-incidents"
  action_group_short_name = "DevOpsAlerts"
  alert_email             = var.alert_email
  webhook_url             = var.webhook_url
  retention_in_days       = var.retention_in_days
  daily_quota_gb          = var.daily_quota_gb
  tags                    = var.tags
}

# 3. Module: Business Continuity & Disaster Recovery (Backup, RSV, Secondary DR Target)
module "disaster_recovery" {
  source                 = "./modules/disaster_recovery"
  resource_group_name    = azurerm_resource_group.primary_rg.name
  primary_location       = var.primary_location
  secondary_location     = var.secondary_location
  vault_name             = "rsv-${substr(var.project_name, 0, 8)}-${random_string.suffix.result}"
  backup_policy_name     = "policy-vm-enterprise-daily"
  dr_resource_group_name = "rg-${var.project_name}-dr-${var.secondary_location}"
  dr_vnet_name           = "vnet-dr-${var.secondary_location}"
  dr_vnet_address_space  = var.dr_vnet_address_space
  dr_subnet_prefix       = var.dr_subnet_prefix
  asr_cache_storage_name = "stasrcache${random_string.suffix.result}"
  tags                   = var.tags
}
