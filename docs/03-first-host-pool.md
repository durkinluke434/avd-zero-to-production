# 3. Your first host pool

**Goal:** sign in to a Windows 11 multi-session desktop from the Windows App.

## Steps

1. Portal → **Azure Virtual Desktop** → **Host pools** → **Create**.
    - Name `hp-avdlab-pooled-uks`, location UK South
    - Preferred app group type: **Desktop**
    - Host pool type: **Pooled**, load balancing **Breadth-first**, max session limit **4**
2. **Virtual machines** tab:
    - Add VMs: **Yes**, prefix `avdlab`, count **2**
    - Image: **Windows 11 Enterprise multi-session + Microsoft 365 Apps** (latest)
    - Size: `Standard_D2s_v5`
    - Network: `vnet-avdlab-uks` / `snet-sessionhosts`
    - Domain to join: **Microsoft Entra ID**, enrol with Intune: optional
    - Local admin: your own username and a strong password
3. **Workspace** tab: register the desktop app group to a new workspace `ws-avdlab-uks`.
4. After deployment: **Application groups** → `hp-avdlab-pooled-uks-DAG` → **Assignments** → add `sg-avd-users`.
5. **Host pool → RDP Properties → Advanced**, confirm it includes:

    ```
    targetisaadjoined:i:1;enablerdsaadauth:i:1;
    ```

6. Install the **Windows App** on your machine (or use the web client at `https://windows.cloud.microsoft`), sign in as `avd.user1`, and open the desktop.

## Personal desktops (lecture 3.5)

Create a second host pool of type **Personal** with **Start VM on Connect** turned on. Give the Azure Virtual Desktop service principal the **Desktop Virtualization Power On Contributor** role on the subscription or resource group first.

## Check it worked

- Both session hosts show **Available** in the host pool.
- You reach a Windows 11 desktop as `avd.user1`.

## Teardown

Deallocate both VMs with [`scripts/Stop-AvdLab.ps1`](../scripts/Stop-AvdLab.ps1). Delete the personal host pool and its VM.
