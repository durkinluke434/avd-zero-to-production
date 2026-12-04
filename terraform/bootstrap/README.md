# Bootstrap: the pipeline's identity

A separate, run-once Terraform root module. A pipeline can't use a service connection to create that same service connection, so this runs from **your** machine before the workload pipeline exists.

It creates:

| Resource | Default name |
|---|---|
| Resource group (survives a lab teardown) | `rg-avd-bootstrap-uks` |
| User-assigned managed identity (what the pipeline runs as) | `id-avd-ado-deploy-uks` |
| Azure DevOps ARM service connection, scheme `WorkloadIdentityFederation` | `sc-avd-lab-wif` |
| Federated credential on the identity; issuer and subject read from the service connection | `fic-avd-ado-wif` |
| Contributor + Role Based Access Control Administrator at subscription scope (**lab only**) | — |
| Storage Blob Data Contributor on the state storage account | — |
| Key Vault Secrets Officer on the Key Vault (when `key_vault_name` is set) | — |
| Azure DevOps variable group and environment | `vg-avd-lab`, `avd-lab` |

## Before you run it

- Run `scripts/01-prerequisites.ps1` first (state storage, Key Vault, Entra group).
- You need rights to create role assignments on the subscription (Owner, or User Access Administrator plus Contributor).
- In Azure DevOps you need rights to create service connections, variable groups and environments in the project. Create a short-lived PAT for this run only.
- If `vg-avd-lab` or `avd-lab` already exist, set `create_variable_group` / `create_ado_environment` to `false`.

## Run (PowerShell)

```powershell
cd terraform/bootstrap
Copy-Item terraform.tfvars.example terraform.tfvars   # then edit it
az login
az account set --subscription '<your-subscription-id>'
$env:AZDO_ORG_SERVICE_URL       = 'https://dev.azure.com/<your-org>'
$env:AZDO_PERSONAL_ACCESS_TOKEN = '<short-lived PAT>'

terraform init
terraform fmt -check
terraform validate
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
terraform output

Remove-Item Env:AZDO_PERSONAL_ACCESS_TOKEN
```

## Afterwards, in Azure DevOps

1. **Pipelines → Environments → avd-lab → Approvals and checks → Approvals.** Creating the environment does not create an approval gate.
2. Create the pipeline from `pipelines/azure-pipelines.yml`.
3. Authorise only that pipeline to use `sc-avd-lab-wif` and `vg-avd-lab`.

## State

The bootstrap uses **local** state (`terraform.tfstate`, gitignored). Keep it safe and backed up, and never commit it or put it in the workload's state. If you keep the bootstrap long term, migrate it to its own protected backend.

## If the pipeline can't authenticate

Compare `terraform output federation_issuer` / `federation_subject` with the federated credential on the managed identity in the Azure portal. Don't hard-code the older `vstoken.dev.azure.com` issuer format.

## Production

The subscription-scope roles are deliberately broad for an isolated lab subscription. In production, pre-create the workload resource group, scope roles to it, and constrain the RBAC Administrator assignment with a condition.
