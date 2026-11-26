variable "resource_group_name" {
  description = "Primary Resource Group Name."
  type        = string
}

variable "primary_location" {
  description = "Primary Azure region."
  type        = string
}

variable "secondary_location" {
  description = "Secondary Disaster Recovery Azure region."
  type        = string
}

variable "vault_name" {
  description = "Recovery Services Vault name."
  type        = string
}

variable "backup_policy_name" {
  description = "VM Backup policy name."
  type        = string
  default     = "policy-vm-enterprise-daily"
}

variable "dr_resource_group_name" {
  description = "Target Resource Group name in secondary region."
  type        = string
}

variable "dr_vnet_name" {
  description = "Target VNet name in secondary region."
  type        = string
  default     = "vnet-dr-westus"
}

variable "dr_vnet_address_space" {
  description = "Target VNet CIDR block in secondary region."
  type        = list(string)
  default     = ["10.200.0.0/16"]
}

variable "dr_subnet_prefix" {
  description = "Target Subnet CIDR in secondary region."
  type        = string
  default     = "10.200.1.0/24"
}

variable "asr_cache_storage_name" {
  description = "Storage account name for ASR replication cache."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}

