# 0. Lab setup and cost control

**Goal:** a personal Azure subscription with a budget alert, a test user, and an AVD users group, ready for every lab that follows.

## Steps

1. **Create a personal subscription.** Use pay-as-you-go or a free trial, signed in with a personal account. Never use a work or client tenant for this course.
2. **Add a budget.** Portal → **Cost Management** → **Budgets** → **Add**.
    - Scope: your lab subscription
    - Amount: £30 a month (adjust to taste)
    - Alerts at 50%, 80% and 100% of actual cost, sent to your email
3. **Create a resource group for the portal labs:** `rg-avdlab-portal-uks` in **UK South**.
4. **Create a test user** in Microsoft Entra ID: `avd.user1@<yourtenant>.onmicrosoft.com`.
5. **Create a security group** `sg-avd-users` and add the test user.
6. **Licence the test user.** Start a Microsoft 365 E3 or Business Premium trial and assign it. This covers the Windows Enterprise rights AVD needs for Windows client session hosts.
7. **Register resource providers** (Cloud Shell):

    ```bash
    az provider register --namespace Microsoft.DesktopVirtualization
    az provider register --namespace Microsoft.Compute
    az provider register --namespace Microsoft.Storage
    az provider register --namespace Microsoft.Network
    ```

## Check it worked

- The budget shows under **Cost Management → Budgets**.
- `az provider show -n Microsoft.DesktopVirtualization --query registrationState` returns `"Registered"`.

## Cost rules for the whole course

| Resource | Bills when... | What to do |
| --- | --- | --- |
| Session host VMs | Running (compute) and always (disks) | Deallocate after each session, or destroy |
| Azure Bastion | Deployed, by the hour | Deploy only for its lecture, then delete |
| Azure Firewall | Deployed, by the hour | Deploy only for its lecture, then delete |
| Public IPs | Allocated | Delete with the resource that uses them |
| Storage account | Data stored | Pennies in the lab; delete at the end |
| Log Analytics | Data ingested | Small in the lab; keep retention at 30 days |

Stop everything quickly with [`scripts/Stop-AvdLab.ps1`](../scripts/Stop-AvdLab.ps1), or delete the resource group when you're finished with a section.
