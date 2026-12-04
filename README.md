# Azure Virtual Desktop as Code — Terraform + Azure DevOps

Follow-along configuration for the **Build It as Code** video: deploy Azure Virtual Desktop with Terraform through an approval-gated Azure DevOps pipeline, using workload identity federation (no client secrets) and Microsoft Entra single sign-on.

> **This is a lab, not a production blueprint.** The pipeline identity gets broad subscription-level rights, there's no FSLogix, scaling, monitoring or image pipeline, and the network is deliberately simple. Run it in a subscription you can afford to experiment in.

## What you get

```
Azure DevOps                          Azure (UK South by default)
────────────                          ───────────────────────────
Validate ─► Plan (saved tfplan)       rg-tfstate-lab-uks   Terraform state (created first)
            │                         rg-avd-secrets-uks   Key Vault (created first)
            ▼                         rg-avd-bootstrap-uks Pipeline managed identity
      Approval (avd-lab)              rg-avd-lab-uks       VNet 10.10.0.0/16, subnet 10.10.1.0/24,
            │                                              NSG, NAT Gateway, host pool (pooled,
            ▼                                              BreadthFirst, 4 sessions), desktop app
Apply exactly the saved plan                               group, workspace, 2 × Windows 11
                                                           multi-session hosts (private NICs,
                                                           Entra joined), role assignments
```

## Before you start

- **Costs money while it exists:** two VMs, a NAT Gateway and its public IP, storage and Key Vault. Deallocate the hosts or destroy the lab when you're done.
- **Licensing:** your users need a licence that covers Windows 11 Enterprise multi-session for Azure Virtual Desktop (for example Microsoft 365 E3/E5/A3/A5/F3/Business Premium, or Windows Enterprise E3/E5).
- **Quota:** check you have vCPU quota for the VM family in your region (`az vm list-usage --location uksouth -o table`). The default is `Standard_D2s_v6`. The video's first choice, Dsv5, had zero quota.
- **Permissions:**
  - Azure: Owner on the subscription, or Contributor plus User Access Administrator.
  - Entra: Application Administrator or Cloud Application Administrator (for the SSO setting).
  - Azure DevOps: Project Administrator, or rights to create service connections, variable groups, environments and pipelines.
- **Tools:** Terraform 1.9+ (the video used 1.17.2), Azure CLI, PowerShell 7, and the Microsoft Graph PowerShell SDK.

## Steps

### 1. Prerequisites — state storage, Key Vault, user group

```powershell
./scripts/01-prerequisites.ps1 -StateStorageAccountName <globally-unique-name> -KeyVaultName <globally-unique-name>
```

Then add your test user to `grp-avd-lab-users`.

### 2. Bootstrap — the pipeline's identity and service connection

Follow [`terraform/bootstrap/README.md`](terraform/bootstrap/README.md). It runs once from your machine with a short-lived Azure DevOps PAT and creates the managed identity, the federated service connection, role assignments, the variable group and the `avd-lab` environment.

Then, in Azure DevOps:
- add an **Approvals** check to the `avd-lab` environment;
- create the pipeline from `pipelines/azure-pipelines.yml`;
- authorise only that pipeline to use the service connection and variable group.

### 3. Tenant setting for single sign-on (one time)

```powershell
./scripts/02-enable-entra-sso.ps1
```

Without this, `enablerdsaadauth:i:1` on the host pool doesn't give you SSO.

### 4. Your values

1. In `terraform/backend.tf`, replace the storage account name with yours.
2. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` and set the Key Vault name.
3. Commit both to **your own private** repo. The pipeline reads them, and neither holds secrets. Your subscription ID and group object ID come from the variable group.

### 5. Run the pipeline

Push to `main`. Validate and Plan run, then Apply waits for your approval. Review the plan before approving: Apply runs exactly that plan.

### 6. Check it actually works

A green pipeline isn't the finish line.

- **Azure portal → Azure Virtual Desktop → Host pools → vdpool-lab-uks → Session hosts:** both hosts show **Available**.
- **[Windows App](https://windows.cloud.microsoft) or the Windows App client:** sign in as your test user, open the **AVD Lab Desktop**, and you should land on the desktop without a second password prompt.
- **Optional drift check:** a second `terraform plan` shows no changes. After the registration token rotates (24 hours by default), expect a plan to refresh the token; that's normal.

## Tear down

```powershell
cd terraform
az login
$env:TF_VAR_subscription_id          = '<subscription-id>'
$env:TF_VAR_avd_user_group_object_id = '<group-object-id>'
terraform init
terraform destroy
```

Then **delete the stale Entra device objects** for `avd-lab-sh-01` and `avd-lab-sh-02` (Entra admin center → Devices). If you skip this, redeploying with the same names fails the Entra join with `0x801c0083` (hostname already in use).

The state storage, Key Vault and bootstrap live outside the workload, so they survive. Remove them separately when you're finished for good.

## Repository layout

```
pipelines/azure-pipelines.yml   Validate → Plan → approval → Apply
scripts/                        prerequisites and SSO tenant setting
terraform/                      the AVD workload (remote state)
  backend.tf providers.tf variables.tf network.tf hostpool.tf
  sessionhosts.tf rbac.tf outputs.tf terraform.tfvars.example
terraform/bootstrap/            run-once identity setup (local state)
docs/                           architecture, troubleshooting, differences from the video
```

## Never commit

Terraform state, saved plans (`tfplan`), `terraform/bootstrap/terraform.tfvars`, your PAT, or any password. The `.gitignore` covers the files; the PAT and passwords are on you.

## More

- [docs/architecture.md](docs/architecture.md) — design decisions
- [docs/troubleshooting.md](docs/troubleshooting.md) — the real errors from the build and how they were fixed
- [docs/differences-from-video.md](docs/differences-from-video.md) — what changed between the recorded build and this repo
