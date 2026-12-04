# Differences from the recorded build

The repo follows the build shown in the video. These changes make it reusable and fix things that came up afterwards:

| Change | Why |
|---|---|
| Key Vault is created beforehand in its own resource group (`rg-avd-secrets-uks`) | In the recorded build the vault sat inside the workload resource group, which had to be imported, and it would block a clean `terraform destroy` |
| `imports.tf` removed | It held IDs for the original environment. See `docs/troubleshooting.md` for the pattern |
| Resource names are variables with the video's names as defaults | So you can change region or naming without editing every file |
| Backend storage account is a placeholder | Storage account names are globally unique |
| `federation.tf` uses `user_assigned_identity_id` and drops `resource_group_name` | `parent_id` is deprecated in AzureRM 4.x and `resource_group_name` is unused; both go in v5 |
| Azure DevOps, Random and Time providers have version constraints | Matching the versions in the lock files |
| `lifecycle { ignore_changes = [protected_settings] }` on the DSC extension | Stops every registration-token rotation from re-running DSC on registered hosts |
| `principal_type = "Group"` on user role assignments | Avoids replication-delay failures for new groups |
| `license_type = "Windows_Client"` on session hosts | Declares eligible Windows client licensing for AVD |
| Prefix validation (9 characters or fewer) | Windows computer names are limited to 15 characters |
| `scripts/` added | Prerequisites and the SSO tenant setting were manual steps in the video |

Not validated as a fresh end-to-end deployment from this exact repo yet. If you hit something, open an issue with the error text (IDs removed).
