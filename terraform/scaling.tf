# Section 9: autoscale. Hosts ramp up before work and are deallocated in the evening.
# Days with no schedule (weekends) are left alone, so hosts stay deallocated from Friday's ramp-down,
# and Start VM on Connect brings one up if someone signs in.

resource "azurerm_virtual_desktop_scaling_plan" "this" {
  name                = "sp-${local.name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  friendly_name       = "Weekday schedule"
  time_zone           = var.time_zone
  tags                = var.tags

  schedule {
    name         = "Weekdays"
    days_of_week = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]

    ramp_up_start_time                 = "07:00"
    ramp_up_load_balancing_algorithm   = "BreadthFirst"
    ramp_up_minimum_hosts_percent      = 50
    ramp_up_capacity_threshold_percent = 60

    peak_start_time               = "09:00"
    peak_load_balancing_algorithm = "DepthFirst"

    ramp_down_start_time                 = "17:00"
    ramp_down_load_balancing_algorithm   = "DepthFirst"
    ramp_down_minimum_hosts_percent      = 0
    ramp_down_capacity_threshold_percent = 90
    ramp_down_force_logoff_users         = false
    ramp_down_wait_time_minutes          = 30
    ramp_down_notification_message       = "Please save your work and sign out. This desktop will shut down soon."
    ramp_down_stop_hosts_when            = "ZeroSessions"

    off_peak_start_time               = "19:00"
    off_peak_load_balancing_algorithm = "DepthFirst"
  }

  host_pool {
    hostpool_id          = azurerm_virtual_desktop_host_pool.this.id
    scaling_plan_enabled = true
  }

  depends_on = [azurerm_role_assignment.avd_power_on_off]
}
