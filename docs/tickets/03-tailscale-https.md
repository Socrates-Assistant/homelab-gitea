# 03 Tailscale on every device, HTTPS on

**Goal:** all my devices on one tailnet, and the tailnet can issue HTTPS certificates.

## Steps
1. Install Tailscale on Mac mini, MacBook Pro, iPad mini, iPhone. Sign in to the same account on each.
2. On the Mac mini: Tailscale menu bar > Settings > turn on **Run at login**. If `tailscale` isn't found in Terminal, enable the CLI from the Tailscale app's settings.
3. Admin console (login.tailscale.com/admin) > **DNS**: MagicDNS on, then **HTTPS Certificates: Enable**.
4. Admin console > Machines: note the Mac mini's full name, e.g. `mac-mini.tail1234.ts.net`. That is your `GITEA_DOMAIN`.
5. Optional: on the Mac mini's row, **Disable key expiry** so the server never drops off the tailnet.

## Acceptance criteria
- [ ] From the iPhone on cellular, the Tailscale app shows the Mac mini as connected.
- [ ] `tailscale status` on the Mac mini lists all four devices.

## Blocked by
01
