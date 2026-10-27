# 2. Foundations: network and identity

**Goal:** a VNet ready for session hosts, plus a clear identity decision.

This course uses **Microsoft Entra ID-joined** session hosts. No domain controllers are needed, which keeps the lab cheap and simple. AD DS and Entra Domain Services joins are explained in the lectures but not built.

## Steps

1. **Create the VNet** in `rg-avdlab-portal-uks`:
    - Name `vnet-avdlab-uks`, address space `10.20.0.0/16`
    - Subnet `snet-sessionhosts`: `10.20.1.0/24`
    - Subnet `AzureBastionSubnet`: `10.20.255.0/26` (the name must be exact)
2. **Create an NSG** `nsg-sessionhosts` and associate it with `snet-sessionhosts`. Add **no inbound rules**: AVD uses reverse connect.
3. **Deploy Bastion (optional)** only if you'll use it this session. Basic SKU, then delete it after.
4. **Assign RBAC** on the resource group to your test group `sg-avd-users`:
    - **Virtual Machine User Login** (needed to sign in to Entra ID-joined hosts)

## Check it worked

- `snet-sessionhosts` shows the NSG under **Network security group**.
- The NSG has only the default inbound rules.
- `sg-avd-users` shows **Virtual Machine User Login** under the resource group's **Access control (IAM)**.

## Teardown

Delete Bastion and its public IP if you created them. Keep the VNet; it's free and section 3 uses it.
