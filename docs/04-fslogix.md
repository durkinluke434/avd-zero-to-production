# 4. User profiles with FSLogix

**Goal:** a user profile that follows the user between session hosts.

## Steps

1. **Create a storage account**: `stavdlab<random>`, Standard, LRS, UK South. Disable public blob access.
2. **Create a file share** `profiles`, 100 GiB quota, transaction optimised.
3. **Enable identity-based access**: storage account → **File shares** → **Identity-based access** → **Microsoft Entra Kerberos**. Then, in Entra ID → **App registrations** → the `[Storage Account] ...file.core.windows.net` app → **API permissions**, **grant admin consent**.
4. **Share permissions**: on the storage account's **Access control (IAM)**, assign `sg-avd-users` **Storage File Data SMB Share Contributor**. Assign yourself **Storage File Data SMB Share Elevated Contributor**.
5. **Directory permissions**: follow the lecture to set NTFS permissions so each user can create only their own profile folder.
6. **Configure FSLogix on the session hosts.** Two options:
    - **Course method:** an Intune settings catalog policy (FSLogix → Profile Containers): `Enabled = 1`, `VHDLocations = \\stavdlab<random>.file.core.windows.net\profiles`, `DeleteLocalProfileWhenVHDShouldApply = 1`, `FlipFlopProfileDirectoryName = 1`
    - **Quick method:** run [`scripts/Set-FSLogixProfile.ps1`](../scripts/Set-FSLogixProfile.ps1) on each host
7. Both methods also set **CloudKerberosTicketRetrievalEnabled = 1**, which Entra-joined hosts need to reach the share.
8. Restart the session hosts.

## Lecture 4.5 extras

- **ODFC containers:** a separate container for Microsoft 365 data (Outlook OST, Teams cache).
- **Cloud Cache:** writes profiles to two locations at once for resilience. Show it in config only.
- **App masking:** hide an app from users not in a group.

## Check it worked

1. Sign in as `avd.user1`, change the wallpaper, create a file on the desktop, sign out.
2. Put the first host in **drain mode** so you land on the other one.
3. Sign in again. The wallpaper and file should be there.
4. The `profiles` share shows a folder named `<SID>_avd.user1` holding a `.vhdx`.

## Teardown

Deallocate the session hosts. Keep the storage account for later sections.
