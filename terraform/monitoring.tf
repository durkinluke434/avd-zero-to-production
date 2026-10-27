# Section 9: diagnostics for AVD Insights.
# Session host performance counters and events come from a data collection rule; create it once from
# Host pool > Insights > configuration workbook (shown in lecture 9.1).

resource "azurerm_log_analytics_workspace" "this" {
  name                = "log-${local.name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "host_pool" {
  name                       = "diag-to-log"
  target_resource_id         = azurerm_virtual_desktop_host_pool.this.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = ["Checkpoint", "Error", "Management", "Connection", "HostRegistration", "AgentHealthStatus"]
    content {
      category = enabled_log.value
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "app_group" {
  name                       = "diag-to-log"
  target_resource_id         = azurerm_virtual_desktop_application_group.desktop.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = ["Checkpoint", "Error", "Management"]
    content {
      category = enabled_log.value
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "workspace" {
  name                       = "diag-to-log"
  target_resource_id         = azurerm_virtual_desktop_workspace.this.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = ["Checkpoint", "Error", "Management", "Feed"]
    content {
      category = enabled_log.value
    }
  }
}
