# 1. Primary Recovery Services Vault (RSV) with Geo-Redundant Storage
resource "azurerm_recovery_services_vault" "rsv" {
  name                         = var.vault_name
  location                     = var.primary_location
  resource_group_name          = var.resource_group_name
  sku                          = "Standard"
  storage_mode_type            = "GeoRedundant"
  cross_region_restore_enabled = true
  soft_delete_enabled          = true
  tags                         = var.tags
}

# 2. Enterprise VM Backup Policy (Daily + LTR)
resource "azurerm_backup_policy_vm" "policy" {
  name                = var.backup_policy_name
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.rsv.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  retention_daily {
    count = 30
  }

  retention_weekly {
    count    = 12
    weekdays = ["Sunday"]
  }

  retention_monthly {
    count    = 12
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }
}

# 3. Secondary DR Target Region Baseline (West US)
resource "azurerm_resource_group" "dr_rg" {
  name     = var.dr_resource_group_name
  location = var.secondary_location
  tags     = var.tags
}

resource "azurerm_virtual_network" "dr_vnet" {
  name                = var.dr_vnet_name
  location            = azurerm_resource_group.dr_rg.location
  resource_group_name = azurerm_resource_group.dr_rg.name
  address_space       = var.dr_vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "dr_subnet" {
  name                 = "snet-workload-dr"
  resource_group_name  = azurerm_resource_group.dr_rg.name
  virtual_network_name = azurerm_virtual_network.dr_vnet.name
  address_prefixes     = [var.dr_subnet_prefix]
}

# 4. ASR Replication Cache Storage Account
resource "azurerm_storage_account" "asr_cache" {
  name                     = var.asr_cache_storage_name
  resource_group_name      = var.resource_group_name
  location                 = var.primary_location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  tags                     = var.tags
}

