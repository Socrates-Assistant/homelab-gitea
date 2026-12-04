# 04 Run Gitea behind Tailscale Serve

**Goal:** Gitea is up and reachable at `https://<GITEA_DOMAIN>/`.

## Steps
1. On the Mac mini:
   ```sh
   mkdir -p ~/homelab
   git clone https://github.com/<you>/homelab-gitea.git ~/homelab/gitea
   cd ~/homelab/gitea
   cp .env.example .env
   sed -i '' "s/^DB_PASSWORD=.*/DB_PASSWORD=$(openssl rand -hex 24)/" .env
   open -e .env   # set GITEA_DOMAIN, TZ, BACKUP_DIR
   ```
2. `docker compose config`: check that `ports` shows `host_ip: 127.0.0.1` for 3000 and that no `change-me` value is left.
3. `docker compose up -d`, then `docker compose ps` (both running) and `docker compose logs -f server` until it says it's listening.
4. `tailscale serve --bg 3000`
5. **Immediately** open `https://<GITEA_DOMAIN>/`. On the setup page:
   - Database: PostgreSQL, host `db:5432`, user `gitea`, name `gitea`, password from `.env` (usually pre-filled).
   - Server domain / base URL: should already show your Tailscale name with `https://`. SSH port 222.
   - Optional settings: tick **Disable self-registration** and **Require sign-in to view pages**.
   - Create the admin account here (strong password, into your password manager).
   - Click **Install Gitea**.

## Acceptance criteria
- [ ] Padlock is valid on the Mac mini, MacBook and iPad.
- [ ] `http://<mac-mini-lan-ip>:3000` does not load from the MacBook with Tailscale off.

## Blocked by
02, 03
