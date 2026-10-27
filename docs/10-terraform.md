# 10. Rebuild it with Terraform

**Goal:** destroy the portal build and redeploy the whole environment from [`terraform/`](../terraform/).

## What the code builds

| File | Resources | Section it replaces |
| --- | --- | --- |
| `main.tf` | Resource group, random suffix | 2 |
| `network.tf` | VNet, subnets, NSG, optional Bastion | 2 |
| `avd.tf` | Host pool, registration token, desktop app group, workspace | 3 |
| `session-hosts.tf` | NICs, Windows 11 multi-session VMs, Entra join, AVD agent, FSLogix config | 3, 4 |
| `storage.tf` | Storage account with Entra Kerberos, FSLogix share | 4 |
| `rbac.tf` | User and service principal role assignments | 2, 3, 4, 9 |
| `scaling.tf` | Scaling plan with a weekday schedule | 9 |
| `monitoring.tf` | Log Analytics workspace, diagnostic settings | 9 |

## Steps

1. Delete the portal resource group from earlier sections (or keep it, the names don't clash).
2. Copy and fill in the variables:

    ```bash
    cd terraform
    cp terraform.tfvars.example terraform.tfvars
    ```

    Get your group's object ID with:

    ```bash
    az ad group show --group sg-avd-users --query id -o tsv
    ```

3. Deploy:

    ```bash
    terraform init
    terraform plan -out tfplan
    terraform apply tfplan
    ```

4. **One manual step Terraform doesn't cover:** grant admin consent for the storage account's Entra Kerberos app registration (see section 4, step 3). `terraform output fslogix_storage_account` gives you the name to look for.
5. **Restart the session hosts once** so the Kerberos setting applied by [`scripts/Set-FSLogixProfile.ps1`](../scripts/Set-FSLogixProfile.ps1) takes effect (Terraform runs that script on each host for you):

    ```bash
    RG=$(terraform output -raw resource_group_name)
    az vm restart --ids $(az vm list -g $RG --query "[].id" -o tsv)
    ```

    Prefer Intune for FSLogix, as in section 4? Set `configure_fslogix = false`.
6. Sign in with the Windows App as `avd.user1`.

## Run it from Azure DevOps (lecture 10.5)

See [`pipelines/azure-pipelines.yml`](../pipelines/azure-pipelines.yml). It needs:

- A remote state backend (storage account and container) created once by hand. Fill in `backend.tf` from `backend.tf.example`.
- A service connection using workload identity federation, with **Owner** on the lab subscription (needed for role assignments).

## Destroy and redeploy

```bash
terraform destroy
terraform apply
```

The point of the section: the full environment comes back in about 20 minutes, identical every time.

## Check it worked

- `terraform plan` after apply shows **No changes**.
- Session hosts show **Available**; you reach a desktop.
