# Capstone: Northlight Studio

Northlight Studio is a 50-person design firm (fictional). Deliver their AVD environment on your own, using everything from the course.

## Their requirements

1. **Pooled desktops** for 45 office staff, Windows 11 multi-session.
2. **A RemoteApp** for one licensed CAD tool, available only to the 5-person `sg-northlight-cad` group.
3. **MFA** for every AVD sign-in.
4. **Profiles that survive host rebuilds** (FSLogix on Azure Files).
5. **Costs down out of hours:** desktops scale to zero from 19:00 to 07:00 and at weekends.
6. **No public IPs** on any session host; admin access through Bastion or JIT only.
7. **Everything in Terraform**, deployed from a pipeline.

## Constraints

- Region: UK South.
- Budget: assume 50 users with at most 35 concurrent at peak, 4 users per vCPU-light host.

## What to submit

Post in the course Q&A:

1. A link to your public GitHub repo.
2. An architecture diagram (draw.io, Excalidraw or similar).
3. A short README covering: host pool sizing and why, scaling schedule, how you separated CAD access, and your monthly cost estimate from the Azure pricing calculator.

## Marking yourself

| Requirement | Done when... |
| --- | --- |
| Desktops | A test user in `sg-avd-users` reaches a desktop |
| CAD RemoteApp | Only a member of `sg-northlight-cad` sees it |
| MFA | Sign-in log shows the CA policy applied |
| Profiles | Profile persists after a host is deleted and recreated |
| Scaling | Hosts are deallocated at 19:30 on a weekday |
| No public IPs | `az network public-ip list` shows only Bastion's |
| Terraform | `terraform plan` shows no changes after apply |
