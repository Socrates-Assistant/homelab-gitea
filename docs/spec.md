# Spec: homelab-gitea

## Problem
I want my own Git server that I control, that an AI agent can work against with its own limited account, and that I can reach from any of my devices without exposing anything to the internet.

## Users
- Me, on the MacBook Pro (code, Claude Code), iPad mini and iPhone (browse, review).
- A bot account used by Claude Code (Phase 3).

## Must do
1. Run Gitea with PostgreSQL on the Mac mini in OrbStack, restarting on its own after a reboot or power cut.
2. Serve the web UI over HTTPS at `https://<mac-mini>.<tailnet>.ts.net` via Tailscale Serve.
3. Accept `git clone` / `git push` over SSH on port 222 from my devices on the tailnet.
4. Require sign-in to view anything; only the admin can create accounts.
5. Keep every secret out of this repo (`.env` gitignored, `.env.example` with fake values).
6. Produce a backup of database + data folder (including `app.ini`) on an external drive with one command.

## Won't do
- Open any port on the home router, or use a public domain or Let's Encrypt.
- Run Gitea Actions / CI runners (maybe later, not now).
- Store anything in this repo that only works on my machine (no personal paths, no tokens).

## Done means (testable)
- [x] From the iPad on cellular with Tailscale on, `https://<GITEA_DOMAIN>/` shows the Gitea sign-in page with a valid padlock.
- [ ] From a device on home Wi-Fi with Tailscale off, `http://<mac-mini-lan-ip>:3000` does not load.
- [ ] Signed out, a private-browsing window sees only the sign-in page, and there is no "Register" link.
- [x] From the MacBook, `git clone ssh://git@<GITEA_DOMAIN>:222/<user>/test.git` works, and a push shows up in the web UI.
- [x] After restarting the Mac mini and logging in (FileVault), Gitea comes back without me doing anything.
- [x] `./scripts/backup.sh` creates a dated folder with a non-empty `gitea-db.dump` and `gitea-data.tar.gz` that contains `app.ini`.
- [ ] `git log -p` on the GitHub repo contains no real password, token or tailnet name.

## Open questions
- Keep SSH port 222 open on the home LAN (key-only auth), or later move it behind Tailscale Serve TCP too?
- Which external SSD holds backups?
