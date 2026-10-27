# 1. Welcome and AVD fundamentals

**Goal:** understand the AVD building blocks before deploying anything.

## Key ideas

| Component | What it is | Who manages it |
| --- | --- | --- |
| Control plane | Web access, gateway, broker, diagnostics | Microsoft |
| Host pool | A group of identical session host VMs | You |
| Session host | A VM running the AVD agent that users log in to | You |
| Application group | What users get: a full desktop or individual RemoteApps | You |
| Workspace | What users see in the client; groups app groups together | You |

- **Pooled** host pools share VMs between many users (Windows 11 multi-session). **Personal** host pools give each user their own VM.
- Session hosts connect **outbound** to the control plane (reverse connect), so no inbound ports are opened on your VNet.
- **Licensing:** Windows client session hosts need eligible per-user licences (Microsoft 365 E3/E5/A3/A5/F3/Business Premium, or Windows Enterprise E3/E5). Windows Server session hosts need RDS CALs instead.

## Exercise (no cost)

1. Open the Azure portal and search **Azure Virtual Desktop**. Browse the blades: Host pools, Application groups, Workspaces, Scaling plans.
2. Draw the diagram from the README from memory. Label which parts Microsoft runs and which you run.
3. Write down which licence your test user has and whether it covers Windows 11 multi-session.

## Check it worked

You can explain, without notes, the difference between a host pool, an application group and a workspace.
