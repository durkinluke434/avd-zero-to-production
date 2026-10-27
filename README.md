# Azure Virtual Desktop: Zero to Production

Lab files for the course **Azure Virtual Desktop: Zero to Production with Terraform**.

You'll build a secure, monitored, autoscaling Azure Virtual Desktop (AVD) environment twice: first by hand in the Azure portal (sections 1–9), then again as code with Terraform (section 10).

## What's in this repo

| Folder | What it holds |
| --- | --- |
| [`docs/`](docs/) | A lab guide for every section: goal, steps, how to check it worked, teardown |
| [`terraform/`](terraform/) | The finished environment as code: network, host pool, session hosts, FSLogix storage, RBAC, scaling plan, monitoring |
| [`scripts/`](scripts/) | Helper scripts: stop the lab to save money, configure FSLogix on a session host |
| [`pipelines/`](pipelines/) | Azure DevOps pipeline that plans and applies the Terraform |
| [`capstone/`](capstone/) | The capstone brief you complete on your own at the end |

## Architecture

```
Users ──► Windows App client ──► AVD control plane (Microsoft-managed)
                                        │
                     ┌──────────────────┴───────────────────┐
                     │  Workspace ─► Desktop application group │
                     │                    │                     │
                     │               Host pool (pooled)         │
                     └────────────────────┬────────────────────┘
                                          │ reverse connect
   VNet 10.20.0.0/16                      ▼
   ├─ snet-sessionhosts 10.20.1.0/24   Session hosts (Win 11 multi-session, Entra ID joined)
   │                                      │ SMB + Entra Kerberos
   │                                      ▼
   │                                   Azure Files share (FSLogix profiles)
   └─ AzureBastionSubnet 10.20.255.0/26  Bastion (optional, for admin access)

   Log Analytics ◄── diagnostics from host pool, app group, workspace
   Scaling plan ──► starts/stops session hosts on a schedule
```

## Before you start

1. **Use a personal Azure subscription**, never a work or client tenant.
2. **Set a budget alert on day one.** See [`docs/00-lab-setup.md`](docs/00-lab-setup.md).
3. **Tear down after every session.** Running VMs, Bastion and storage all bill. Each lab guide ends with a teardown step.

You'll need:

- An Azure subscription where you're Owner (role assignments are created)
- A Microsoft Entra ID tenant with a test user and a security group for AVD users
- Azure CLI 2.60+ and Terraform 1.6+ (for section 10)
- Licences for test users that include Windows Enterprise E3/E5 per-user rights (a Microsoft 365 E3/E5 trial works), or Microsoft 365 Business Premium

## Course sections

| # | Section | Lab guide |
| --- | --- | --- |
| 0 | Lab setup and cost control | [00-lab-setup.md](docs/00-lab-setup.md) |
| 1 | Welcome and AVD fundamentals | [01-fundamentals.md](docs/01-fundamentals.md) |
| 2 | Foundations: network and identity | [02-network-identity.md](docs/02-network-identity.md) |
| 3 | Your first host pool | [03-first-host-pool.md](docs/03-first-host-pool.md) |
| 4 | User profiles with FSLogix | [04-fslogix.md](docs/04-fslogix.md) |
| 5 | Golden images | [05-golden-images.md](docs/05-golden-images.md) |
| 6 | Delivering apps | [06-delivering-apps.md](docs/06-delivering-apps.md) |
| 7 | Securing AVD | [07-securing-avd.md](docs/07-securing-avd.md) |
| 8 | Connection quality and user experience | [08-connection-quality.md](docs/08-connection-quality.md) |
| 9 | Operate: monitor, scale, recover | [09-operate.md](docs/09-operate.md) |
| 10 | Rebuild it with Terraform | [10-terraform.md](docs/10-terraform.md) |

## Quick start (Terraform)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # then edit it
az login
az account set --subscription "<your-lab-subscription-id>"
terraform init
terraform plan -out tfplan
terraform apply tfplan
```

When you're done:

```bash
terraform destroy
```

## Licence

MIT. See [LICENSE](LICENSE). Use it, fork it, build on it.
