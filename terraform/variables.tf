variable "project_name" {
  description = "Project name prefix."
  type        = string
  default     = "fw-observability"
}

variable "environment" {
  description = "Target environment (prod, staging)."
  type        = string
  default     = "prod"
}

variable "primary_location" {
  description = "Primary Azure region."
  type        = string
  default     = "eastus"
}

variable "secondary_location" {
  description = "Secondary Disaster Recovery Azure region."
  type        = string
  default     = "westus"
}

variable "alert_email" {
  description = "Email recipient for critical incident alerts."
  type        = string
  default     = "firdous.warsi.alerts@example.com"
}

variable "webhook_url" {
  description = "ITSM webhook URL for incident ticketing."
  type        = string
  default     = ""
}

variable "retention_in_days" {
  description = "Log Analytics retention days."
  type        = number
  default     = 30
}

variable "daily_quota_gb" {
  description = "Daily Log Analytics ingestion quota in GB."
  type        = number
  default     = 5
}

variable "dr_vnet_address_space" {
  description = "Disaster Recovery VNet address space."
  type        = list(string)
  default     = ["10.200.0.0/16"]
}

variable "dr_subnet_prefix" {
  description = "Disaster Recovery Subnet prefix."
  type        = string
  default     = "10.200.1.0/24"
}

variable "tags" {
  description = "Tags applied to all monitoring and disaster recovery resources."
  type        = map(string)
  default = {
    Project     = "azure-monitoring-disaster-recovery"
    Owner       = "Firdous Warsi"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
