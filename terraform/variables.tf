variable "subscription_id" {
  description = "Lab subscription ID. Leave null to use ARM_SUBSCRIPTION_ID or the az CLI's current subscription."
  type        = string
  default     = null
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "uksouth"
}

variable "prefix" {
  description = "Short name used in every resource name. Lowercase letters and numbers only, 3-10 characters."
  type        = string
  default     = "avdlab"

  validation {
    condition     = can(regex("^[a-z0-9]{3,10}$", var.prefix))
    error_message = "prefix must be 3-10 lowercase letters or numbers (it's used in the storage account name)."
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default = {
    project = "avd-zero-to-production"
    env     = "lab"
  }
}

# ---------- Network ----------

variable "vnet_address_space" {
  type    = string
  default = "10.20.0.0/16"
}

variable "session_host_subnet_prefix" {
  type    = string
  default = "10.20.1.0/24"
}

variable "bastion_subnet_prefix" {
  type    = string
  default = "10.20.255.0/26"
}

variable "deploy_bastion" {
  description = "Deploy Azure Bastion for admin access. Bills by the hour - leave false unless you need it."
  type        = bool
  default     = false
}

# ---------- Identity ----------

variable "avd_users_group_object_id" {
  description = "Object ID of the Entra ID security group whose members can use the desktop (e.g. sg-avd-users)."
  type        = string
}

# ---------- Host pool ----------

variable "max_sessions_per_host" {
  type    = number
  default = 4
}

# ---------- Session hosts ----------

variable "session_host_count" {
  type    = number
  default = 2
}

variable "vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "admin_username" {
  description = "Local admin username on the session hosts. The password is generated and available as a sensitive output."
  type        = string
  default     = "avdadmin"
}

variable "image" {
  description = "Marketplace image for the session hosts."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "MicrosoftWindowsDesktop"
    offer     = "office-365"
    sku       = "win11-24h2-avd-m365"
    version   = "latest"
  }
}

variable "intune_enroll" {
  description = "Enrol session hosts in Intune during the Entra ID join (needs Intune licences)."
  type        = bool
  default     = false
}

variable "avd_agent_dsc_url" {
  description = <<-EOT
    DSC package that installs the AVD agent and registers the host. Microsoft publishes new versions;
    to get the current one, start creating a host pool in the portal, choose 'Download a template for
    automation' and copy the modulesUrl value.
  EOT
  type        = string
  default     = "https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_09-08-2022.zip"
}

variable "configure_fslogix" {
  description = "Configure FSLogix Profile Containers on each session host with a run command. Set false if you use an Intune policy instead."
  type        = bool
  default     = true
}

# ---------- Storage ----------

variable "profile_share_quota_gb" {
  type    = number
  default = 100
}

# ---------- Scaling ----------

variable "time_zone" {
  description = "Windows time zone ID for the scaling plan."
  type        = string
  default     = "GMT Standard Time"
}

# ---------- Monitoring ----------

variable "log_retention_days" {
  type    = number
  default = 30
}
