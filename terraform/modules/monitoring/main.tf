# 1. Central Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "law" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_in_days
  daily_quota_gb      = var.daily_quota_gb
  tags                = var.tags
}

# 2. Application Insights Telemetry
resource "azurerm_application_insights" "appinsights" {
  name                = var.app_insights_name
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"
  tags                = var.tags
}

# 3. Action Group for Incident Response & Notification
resource "azurerm_monitor_action_group" "action_group" {
  name                = var.action_group_name
  resource_group_name = var.resource_group_name
  short_name          = var.action_group_short_name
  tags                = var.tags

  email_receiver {
    name                    = "DevOps-Alert-Team"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  webhook_receiver {
    name                    = "ITSM-Incident-Webhook"
    service_uri             = var.webhook_url != "" ? var.webhook_url : "https://example.com/alerts"
    use_common_alert_schema = true
  }
}

# 4. Metric Alert: High CPU Utilization (> 80%)
resource "azurerm_monitor_metric_alert" "cpu_alert" {
  count               = length(var.monitored_vm_ids) > 0 ? 1 : 0
  name                = "alert-high-cpu-utilization"
  resource_group_name = var.resource_group_name
  scopes              = var.monitored_vm_ids
  description         = "Triggered when VM CPU utilization exceeds 80% for more than 5 minutes."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.action_group.id
  }
}

# 5. Scheduled Query Rule (KQL Anomaly / Error Alert)
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "kql_alert" {
  name                 = "alert-system-error-spike"
  resource_group_name  = var.resource_group_name
  location             = var.location
  scopes               = [azurerm_log_analytics_workspace.law.id]
  description          = "Triggers when application or system log errors exceed 10 occurrences in 5 minutes."
  severity             = 1
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"
  tags                 = var.tags

  criteria {
    query                   = <<-KQL
      Syslog
      | where SeverityLevel in ("Error", "Critical", "Emergency")
      | summarize ErrorCount = count() by bin(TimeGenerated, 5m)
      | where ErrorCount > 10
    KQL
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.action_group.id]
  }
}

