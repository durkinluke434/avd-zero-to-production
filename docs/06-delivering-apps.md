# 6. Delivering apps

**Goal:** publish a RemoteApp and an App attach package alongside the desktop.

## Steps

### RemoteApp

1. In the host pool, set **Preferred app group type** to match how you'll publish, then create a new **RemoteApp application group** `ag-avdlab-remoteapps`.
2. Add an application from the **Start menu**, e.g. Notepad++ or Excel.
3. Assign `sg-avd-users` and register the group to `ws-avdlab-uks`.
4. Refresh the Windows App: the RemoteApp appears beside the desktop.

### Microsoft 365, OneDrive and Teams (lecture 6.3)

- Use the **Windows 11 multi-session + Microsoft 365 Apps** image, which ships with shared computer activation.
- Confirm OneDrive is in **per-machine** install mode.
- Install the **Remote Desktop WebRTC Redirector Service** and set registry key `HKLM\SOFTWARE\Microsoft\Teams\IsWVDEnvironment = 1` for Teams media optimisation.

### App attach (lecture 6.4)

1. Package an app as MSIX and create a VHDX or CimFS image of it with the **MSIXMGR** tool.
2. Upload the image to the `profiles` storage account (a separate `appattach` share).
3. Host pool → **App attach** → **Add**, then assign it to the RemoteApp or desktop group.

## Check it worked

- The RemoteApp opens in its own window on your local desktop.
- The App attach app appears in the session's Start menu without being installed on the image.

## Teardown

Deallocate the session hosts.
