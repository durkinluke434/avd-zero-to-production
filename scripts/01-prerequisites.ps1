<#
.SYNOPSIS
    Creates what must exist BEFORE the bootstrap and the AVD workload:
    Terraform state storage, a Key Vault for the admin password, and the
    Entra group that gets desktop access.

.DESCRIPTION
    Everything here lives outside the workload resource group, so
    destroying the lab never deletes its own state or the Key Vault.

    Requires Azure CLI, signed in (az login) to the target subscription,
    with rights to create resource groups, storage, Key Vault, role
    assignments and Entra groups.

.EXAMPLE
    ./scripts/01-prerequisites.ps1 -StateStorageAccountName sttfavdlab12345 -KeyVaultName kv-avd-lab-12345
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9]{3,24}$')]
    [string] $StateStorageAccountName,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$')]
    [string] $KeyVaultName,

    [string] $Location               = 'uksouth',
    [string] $StateResourceGroup     = 'rg-tfstate-lab-uks',
    [string] $StateContainerName     = 'tfstate',
    [string] $KeyVaultResourceGroup  = 'rg-avd-secrets-uks',
    [string] $UserGroupName          = 'grp-avd-lab-users'
)

$ErrorActionPreference = 'Stop'

function Invoke-Az {
    # Runs an az command and stops on a non-zero exit code.
    $output = & az @args
    if ($LASTEXITCODE -ne 0) { throw "az $($args -join ' ') failed (exit $LASTEXITCODE)" }
    return $output
}

$subscriptionId = Invoke-Az account show --query id -o tsv
$me             = Invoke-Az ad signed-in-user show --query id -o tsv
Write-Host "Subscription: $subscriptionId"

# --- Terraform state ---------------------------------------------------
Write-Host "Creating state resource group $StateResourceGroup"
Invoke-Az group create --name $StateResourceGroup --location $Location -o none

Write-Host "Creating state storage account $StateStorageAccountName (shared key disabled)"
Invoke-Az storage account create `
    --name $StateStorageAccountName `
    --resource-group $StateResourceGroup `
    --location $Location `
    --sku Standard_LRS `
    --kind StorageV2 `
    --min-tls-version TLS1_2 `
    --allow-blob-public-access false `
    --allow-shared-key-access false `
    -o none

# Control-plane container creation, so no data-plane role is needed yet.
Invoke-Az storage container-rm create `
    --storage-account $StateStorageAccountName `
    --resource-group $StateResourceGroup `
    --name $StateContainerName `
    -o none

# Lets YOU run terraform init/plan/destroy locally against the backend.
$stateId = Invoke-Az storage account show --name $StateStorageAccountName --resource-group $StateResourceGroup --query id -o tsv
Invoke-Az role assignment create --assignee-object-id $me --assignee-principal-type User `
    --role 'Storage Blob Data Contributor' --scope $stateId -o none

# --- Key Vault -----------------------------------------------------------
Write-Host "Creating Key Vault $KeyVaultName in $KeyVaultResourceGroup (Azure RBAC model)"
Invoke-Az group create --name $KeyVaultResourceGroup --location $Location -o none
Invoke-Az keyvault create `
    --name $KeyVaultName `
    --resource-group $KeyVaultResourceGroup `
    --location $Location `
    --enable-rbac-authorization true `
    -o none

# --- Entra group ---------------------------------------------------------
$groupId = Invoke-Az ad group list --display-name $UserGroupName --query "[0].id" -o tsv
if (-not $groupId) {
    Write-Host "Creating Entra group $UserGroupName"
    $groupId = Invoke-Az ad group create --display-name $UserGroupName --mail-nickname $UserGroupName --query id -o tsv
}

Write-Host ''
Write-Host 'Done. Use these values:'
Write-Host "  backend.tf              storage_account_name          = $StateStorageAccountName"
Write-Host "  bootstrap tfvars        state_storage_account_name    = $StateStorageAccountName"
Write-Host "  both tfvars             key_vault_name                = $KeyVaultName"
Write-Host "  both tfvars             key_vault_resource_group_name = $KeyVaultResourceGroup"
Write-Host "  bootstrap tfvars        avd_user_group_object_id      = $groupId"
Write-Host ''
Write-Host "Add your test user to $UserGroupName before testing the desktop."
Write-Host 'Role assignments can take a few minutes to take effect.'
