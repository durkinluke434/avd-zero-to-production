# Troubleshooting — real errors from the recorded build

| Symptom | Cause | Fix |
|---|---|---|
| `terraform fmt -check` fails and prints a filename | HCL not formatted | Run `terraform fmt -recursive` locally, commit, rerun |
| Plan asks for missing variables | Required input not set | Set it in `terraform.tfvars`, or in the variable group for `subscription_id` / `avd_user_group_object_id` |
| Lock file mismatch on the Linux agent | Lock file missing Linux checksums | `terraform providers lock -platform=linux_amd64 -platform=windows_amd64`, then commit. Don't delete the lock file as a "fix" |
| `resource ... already exists` | Resource created outside Terraform (or before state was recorded) | Import it with an `import {}` block (example below). Never delete a live resource just to fix state |
| Key Vault `403 ForbiddenByRbac` on `getSecret` | Pipeline identity has no data-plane role | Key Vault Secrets Officer on the vault (bootstrap does this when `key_vault_name` is set). Contributor does not grant secret access |
| Key Vault secret already exists | Secret created before Terraform recorded it | Import the **versioned** secret ID, then check the plan so the VM password and the secret don't drift apart |
| `Standard_D2s_v5` rejected, quota 0 | No vCPU quota for that family in the region | `az vm list-usage --location <region> -o table`; pick a family with quota or request more |
| AADLoginForWindows fails: mdmId not found | Required setting missing | `settings = jsonencode({ mdmId = "" })` (empty = no Intune enrolment) |
| Entra join `0x801c0083`, hostname in use | Stale device object from an earlier deployment | Confirm it's the stale device, delete it in Entra, rerun |
| DSC fails converting `UseAgentDownloadEndpoint` | Passed as string `"true"` | Use the Boolean `true` inside `jsonencode` |
| Signs in but no SSO / extra password prompt | Old RDP property, or tenant setting missing | `enablerdsaadauth:i:1;` on the host pool **and** `scripts/02-enable-entra-sso.ps1` |
| Desktop missing in Windows App | User not in the group, or roles still propagating | Check group membership, both role assignments and their scopes, then wait a few minutes |
| Apply runs straight away with no approval | Environment has no check | Add an Approvals check to `avd-lab` |

## Importing an existing resource

Add a temporary `imports.tf`, run plan/apply, then delete the file:

```hcl
import {
  to = azurerm_resource_group.avd
  id = "/subscriptions/<subscription-id>/resourceGroups/rg-avd-lab-uks"
}

import {
  to = azurerm_key_vault_secret.avd_admin
  id = "https://<key-vault-name>.vault.azure.net/secrets/avd-local-admin-password/<version>"
}
```

## Partial applies

If an apply fails halfway, the resources that succeeded are real and in state. Read the error, fix the cause, and run a fresh plan before reapplying. A failed apply isn't a rollback.
