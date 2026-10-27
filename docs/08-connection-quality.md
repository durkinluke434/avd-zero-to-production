# 8. Connection quality and user experience

**Goal:** confirm UDP-based RDP Shortpath and tune the user experience.

## Steps

### RDP Shortpath (lecture 8.1)

1. Host pool → **Networking** → **RDP Shortpath**: enable for **public networks (STUN)**.
2. Connect from the Windows App, open **Connection information** (the signal bars at the top of the session).
3. Transport should show **UDP**.

### RDP properties (lecture 8.2)

On the host pool's **RDP Properties**:

| Setting | Lab value |
| --- | --- |
| Clipboard redirection | Enabled |
| Drive redirection | Disabled |
| Printer redirection | Enabled (Universal Print covered in lecture) |
| Camera redirection | All cameras |
| Multiple displays | Enabled |

### Session timeouts and user settings (lecture 8.3)

Use an Intune settings catalog policy (Administrative Templates → Remote Desktop Session Host → Session Time Limits):

- Disconnected session limit: **2 hours**
- Idle session limit: **1 hour**

## Check it worked

- Connection information shows **UDP**.
- Copy and paste works between your PC and the session; your local drives don't appear.

## Teardown

Deallocate the session hosts.
