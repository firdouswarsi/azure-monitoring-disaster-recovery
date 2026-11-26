variable "resource_group_name" {
  description = "Resource Group Name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "workspace_name" {
  description = "Log Analytics Workspace name."
  type        = string
}

variable "app_insights_name" {
  description = "Application Insights name."
  type        = string
}

variable "action_group_name" {
  description = "Action Group Name."
  type        = string
  default     = "ag-incident-response"
}

variable "action_group_short_name" {
  description = "Action Group Short Name (max 12 characters)."
  type        = string
  default     = "DevOpsAlert"
}

variable "alert_email" {
  description = "Email recipient for incident alerts."
  type        = string
  default     = "devops-alerts@firdouswarsi.com"
}

variable "webhook_url" {
  description = "Webhook URL for ITSM integration."
  type        = string
  default     = ""
}

variable "retention_in_days" {
  description = "Retention days in Log Analytics."
  type        = number
  default     = 30
}

variable "daily_quota_gb" {
  description = "Daily ingestion limit in GB (-1 for uncapped)."
  type        = number
  default     = 5
}

variable "monitored_vm_ids" {
  description = "List of Virtual Machine resource IDs for metric alerts."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}

