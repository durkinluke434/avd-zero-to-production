# Architecture and decisions

## Components

- **Azure DevOps:** a WIF service connection runs Validate → Plan (saved plan) → environment approval → Apply (the saved plan).
- **Terraform state:** in `rg-tfstate-lab-uks`, created before anything else and outside the workload, so destroying the lab can't remove its own state. Access uses Entra ID with shared keys disabled.
- **Key Vault:** in `rg-avd-secrets-uks`, also outside the workload. It holds the generated local admin password.
- **Bootstrap:** `rg-avd-bootstrap-uks` holds the pipeline's user-assigned managed identity, which outlives any lab teardown.
- **Workload:** in `rg-avd-lab-uks`.
  - VNet `10.10.0.0/16` → subnet `10.10.1.0/24` → two private session hosts; outbound through the NAT Gateway.
  - Host pool `vdpool-lab-uks` → desktop app group `vdag-desktop-lab-uks` → workspace `vdws-lab-uks`.
- **Access:** the Entra group `grp-avd-lab-users` gets Desktop Virtualization User on the app group and Virtual Machine User Login on the workload resource group.

## Why

- **Entra join** avoids running a domain controller for a lab.
- **Pooled + BreadthFirst** spreads sessions across available hosts.
- **No public IPs and no inbound RDP:** AVD uses reverse connect. The hosts only need outbound access to the required Microsoft endpoints, which the NAT Gateway provides.
- **Workload identity federation** means no long-lived client secret anywhere in the pipeline.
- **Saved plan + approval:** the change you approve is exactly the change that's applied.
- **State and secrets outside the workload:** `terraform destroy` on the lab is safe and repeatable.

## Out of scope

FSLogix with Azure Files, scaling plans, golden images, Conditional Access design, private endpoints, monitoring and patching.

## Production gaps to close

- Scope the pipeline identity to the workload resource group and constrain RBAC Administrator with a condition.
- Centralise egress inspection (Azure Firewall or an NVA) rather than a per-lab NAT Gateway.
- Move bootstrap state to its own protected backend.
- Plan a replacement for the DSC VM extension, which Microsoft retires on 31 March 2028.
