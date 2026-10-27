# 9. Operate: monitor, scale, recover

**Goal:** AVD Insights showing data, and a scaling plan stopping hosts out of hours.

## Steps

### Monitoring (lecture 9.1)

1. Create a Log Analytics workspace `log-avdlab-uks`, retention 30 days.
2. **Host pool → Insights → Open configuration workbook**. Use it to:
    - Send host pool and workspace diagnostics to the workspace
    - Create the data collection rule for session host performance counters and events
3. Wait 15–30 minutes, then open **Insights** again.

### Scaling plan (lecture 9.2)

1. Grant the **Azure Virtual Desktop** service principal **Desktop Virtualization Power On Off Contributor** on the resource group.
2. **Scaling plans → Create**: `sp-avdlab-uks`, time zone **GMT Standard Time**.
3. Weekday schedule:

    | Phase | Start | Load balancing | Min hosts | Capacity threshold |
    | --- | --- | --- | --- | --- |
    | Ramp-up | 07:00 | Breadth-first | 50% | 60% |
    | Peak | 09:00 | Depth-first | — | 60% |
    | Ramp-down | 17:00 | Depth-first | 0% | 90% |
    | Off-peak | 19:00 | Depth-first | — | 90% |

4. Assign the scaling plan to `hp-avdlab-pooled-uks` and enable autoscale.

### Sessions and troubleshooting (lecture 9.3)

- Host pool → **Session hosts**: drain mode, send a message, log off a user.
- Useful KQL in Log Analytics:

    ```kusto
    WVDErrors
    | where TimeGenerated > ago(24h)
    | summarize count() by CodeSymbolic, Source
    | order by count_ desc
    ```

### Updates and recovery (lectures 9.4–9.5)

- Updates: rebuild hosts from a new image version (section 5), rather than patching in place.
- Backup: Azure Files share snapshots for profiles; Azure Backup for personal desktops.
- DR: a second host pool in UK West with FSLogix Cloud Cache. Designed in the lecture, not deployed.

## Check it worked

- Insights shows connection reliability and host performance.
- Outside working hours, the scaling plan has stopped (deallocated) the session hosts.

## Teardown

Leave the scaling plan running: it keeps costs down. Or delete the resource group to end the portal build.
