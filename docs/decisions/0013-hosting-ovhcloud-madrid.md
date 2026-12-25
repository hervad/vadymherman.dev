# 0013. Hosting: OVHcloud VPS-1 LZ in Madrid, monthly

- Status: accepted (supersedes 0008)
- Date: 2026-12-25

## Context
The first VPS (Beauharnois, ADR 0008) ended around 2026-11-08 because its one-month term was not
renewed. When we noticed on 2026-12-23, VPS-1 was sold out in every location we wanted; London and
Madrid each appeared briefly, and London sold out during checkout.

## Options considered
1. **OVHcloud VPS-1 LZ, Madrid**: in the EU, same size as before, account and roles ready. "LZ" is
   a Local Zone, a smaller site: about 5 zł a month more, no extra disks or additional IPs,
   outgoing port 25 blocked. OVHcloud's own pages disagree on whether anti-DDoS is included.
2. **Wait for a regular VPS-1**: 23.62 zł a month, but stock returned only for minutes at a time.
3. **netcup VPS 500**: about €7.98 a month before tax. Its image appears to log in as `root`, so the
   `users_ssh` role would need a change first.
4. **Hetzner**: its small plans were shown as unavailable.

Options 2 to 4 were compared from web pages, not by ordering.

## Decision
Option 1, without a fixed term: 2 vCores, 4 GB RAM, 40 GB network storage, AlmaLinux 10,
**28.88 zł gross per month**.

Server: `vps-ecbdb37b.vps.ovh.net`, IPv4 159.173.81.183, IPv6 2001:41d0:ab00::4:0:28f (both answer
from outside, checked 2026-12-25).

## Consequences
- Renewal was checked this time, not assumed: the OVHcloud console shows "Automatic renewal" and
  "Renews on 25 Jan 2027". Check that date again a week before the first renewal.
- Europe gets shorter round trips than from Canada, North America longer ones. With pages this small
  the difference is a fraction of a second (estimate). ADR 0005 (no CDN at launch) still holds.
- Visitor data stays in the EU, which simplifies the privacy page (step 2.6).
- No commitment, so moving stays cheap. A new server means: DNS records, the inventory address, a
  host key check on the provider's console, then the playbook.
