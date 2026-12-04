# ============================================================
# Azure Virtual Desktop lab - input variables
# ============================================================
# Values that identify YOUR environment (subscription ID, Entra
# group object ID) are passed in by the pipeline from the
# vg-avd-lab variable group, so they never need to be committed.

# ------------------------------------------------------------
# 1. General
# ------------------------------------------------------------

variable "subscription_id" {
  description = "Azure subscription ID for the AVD deployment (TF_VAR_subscription_id in the pipeline)"
  type        = string
}

variable "location" {
  description = "Azure region for AVD resources"
  type        = string
  default     = "uksouth"
}

variable "prefix" {
  description = "Naming prefix for session hosts and their NICs and extensions"
  type        = string
  default     = "avd-lab"

  validation {
    # Windows computer names are limited to 15 characters: prefix + "-sh-01".
    condition     = length(var.prefix) <= 9
    error_message = "Prefix must be 9 characters or fewer so session host names stay within 15 characters."
  }
}

variable "resource_group_name" {
  description = "Resource group for the AVD workload (created by this configuration)"
  type        = string
  default     = "rg-avd-lab-uks"
}

# ------------------------------------------------------------
# 2. Networking
# ------------------------------------------------------------

variable "vnet_name" {
  type    = string
  default = "vnet-avd-lab-uks"
}

variable "vnet_address_space" {
  type    = list(string)
  default = ["10.10.0.0/16"]
}

variable "subnet_name" {
  type    = string
  default = "snet-avd"
}

variable "subnet_address_prefixes" {
  type    = list(string)
  default = ["10.10.1.0/24"]
}

variable "nsg_name" {
  type    = string
  default = "nsg-avd-lab-uks"
}

variable "nat_gateway_name" {
  type    = string
  default = "nat-avd-lab-uks"
}

variable "nat_public_ip_name" {
  type    = string
  default = "pip-avd-nat-uks"
}

# ------------------------------------------------------------
# 3. AVD control plane
# ------------------------------------------------------------

variable "host_pool_name" {
  type    = string
  default = "vdpool-lab-uks"
}

variable "max_sessions_per_host" {
  description = "Maximum concurrent sessions per session host"
  type        = number
  default     = 4
}

variable "desktop_app_group_name" {
  type    = string
  default = "vdag-desktop-lab-uks"
}

variable "workspace_name" {
  type    = string
  default = "vdws-lab-uks"
}

variable "registration_token_rotation_hours" {
  description = "How long each host pool registration token is valid before Terraform rotates it (maximum 27 days)"
  type        = number
  default     = 24

  validation {
    condition     = var.registration_token_rotation_hours > 0 && var.registration_token_rotation_hours <= 648 && floor(var.registration_token_rotation_hours) == var.registration_token_rotation_hours
    error_message = "Rotation interval must be a whole number of hours between 1 and 648 (27 days)."
  }
}

# ------------------------------------------------------------
# 4. Session hosts
# ------------------------------------------------------------

variable "vm_count" {
  description = "Number of AVD session hosts"
  type        = number
  default     = 2

  validation {
    condition     = var.vm_count >= 1 && floor(var.vm_count) == var.vm_count
    error_message = "VM count must be a positive whole number."
  }
}

variable "vm_size" {
  description = "Session host VM size. Check regional quota for the family first (az vm list-usage)."
  type        = string
  default     = "Standard_D2s_v6"
}

variable "session_host_license_type" {
  description = "Windows client licence attestation for AVD session hosts"
  type        = string
  default     = "Windows_Client"
}

variable "image_publisher" {
  type    = string
  default = "MicrosoftWindowsDesktop"
}

variable "image_offer" {
  type    = string
  default = "office-365"
}

variable "image_sku" {
  description = "Windows 11 Enterprise multi-session + Microsoft 365 Apps"
  type        = string
  default     = "win11-24h2-avd-m365"
}

variable "image_version" {
  type    = string
  default = "latest"
}

variable "os_disk_caching" {
  type    = string
  default = "ReadWrite"
}

variable "os_disk_storage_account_type" {
  type    = string
  default = "Premium_LRS"
}

variable "admin_username" {
  description = "Local administrator username (the password is generated and stored in Key Vault)"
  type        = string
  default     = "avdlocaladmin"
}

variable "admin_password_length" {
  type    = number
  default = 24
}

variable "aad_login_extension_version" {
  description = "AADLoginForWindows extension handler version"
  type        = string
  default     = "1.0"
}

variable "dsc_extension_version" {
  description = "PowerShell DSC extension handler version"
  type        = string
  default     = "2.73"
}

variable "avd_dsc_configuration_url" {
  description = "AVD session host registration package (Microsoft gallery artifact). Check for a newer Configuration_*.zip if registration fails."
  type        = string
  default     = "https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.03419.1309.zip"
}

# ------------------------------------------------------------
# 5. Key Vault (created beforehand, outside this configuration)
# ------------------------------------------------------------

variable "key_vault_name" {
  description = "Existing Key Vault (Azure RBAC permission model) that stores the local admin password"
  type        = string
}

variable "key_vault_resource_group_name" {
  description = "Resource group of the existing Key Vault. Keep it OUTSIDE the workload resource group."
  type        = string
  default     = "rg-avd-secrets-uks"
}

variable "admin_password_secret_name" {
  type    = string
  default = "avd-local-admin-password"
}

# ------------------------------------------------------------
# 6. Access
# ------------------------------------------------------------

variable "avd_user_group_object_id" {
  description = "Object ID of the Entra security group allowed to use the desktop (TF_VAR_avd_user_group_object_id in the pipeline)"
  type        = string

  validation {
    condition     = length(trimspace(var.avd_user_group_object_id)) > 0
    error_message = "An Entra group object ID is required."
  }
}
