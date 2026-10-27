# 7. Securing AVD

**Goal:** MFA on every AVD sign-in and hardened session hosts.

## Steps

### Conditional Access and SSO (lectures 7.1–7.2)

1. Entra ID → **Protection** → **Conditional Access** → new policy `CA-AVD-RequireMFA`:
    - Users: `sg-avd-users` (exclude a break-glass account)
    - Target resources: **Azure Virtual Desktop** and **Microsoft Remote Desktop** / **Windows Cloud Login**
    - Grant: **Require multifactor authentication**
    - Start in **Report-only**, check sign-in logs, then turn **On**
2. Single sign-on is enabled by the RDP property `enablerdsaadauth:i:1` you set in section 3.

### Defender (lecture 7.3)

1. **Defender for Cloud** → **Environment settings** → turn on **Defender for Servers Plan 1** for the lab subscription (free trial period).
2. Confirm session hosts appear in Defender for Endpoint onboarding.
3. Check **Defender Antivirus** exclusions for FSLogix VHDX files are in place, as documented in the lecture.

### Network (lecture 7.4)

- Session host NSG: no inbound rules.
- Optional: send outbound traffic through Azure Firewall with a UDR, allowing the AVD FQDN tag `WindowsVirtualDesktop`. Deploy for the lecture only.
- Private Link: show the design; not deployed in the lab.

### Admin access (lecture 7.5)

Use **Bastion** or **Just-in-time VM access** instead of public RDP. Never put a public IP on a session host.

### Host hardening (lecture 7.6)

- **Trusted Launch** (Secure Boot and vTPM) is on by default for Gen2 images.
- **Controlled Folder Access** and **App Control for Business** via Intune endpoint security policies.

## Check it worked

- Signing in to the Windows App as `avd.user1` triggers an MFA prompt.
- Sign-in logs show the CA policy as **Success**.
- Session hosts show **Healthy** in Defender for Cloud inventory.

## Teardown

Delete Bastion and Firewall if deployed. Turn Defender for Servers off if you won't use it again. Deallocate hosts.
