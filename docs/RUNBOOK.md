# Runbook: Phase 1, Gitea on the Mac mini

How this server was built, every step in order with the exact commands, plus the problems hit along the way. Follow it to rebuild from scratch (about 1 to 2 hours). Placeholders: `<GITEA_DOMAIN>` is the Mac mini's Tailscale name (`<machine>.<tailnet>.ts.net`, no trailing dot), `<gitea-user>` the Gitea admin, `<github-user>` the GitHub account. No secrets live here; they are in `.env` on the Mac mini and in a password manager.

**Golden rule for pasting:** run one command at a time. Pasting a whole block made commands run before the previous one (like `nano`) had finished, and long lines got split.

## Setup, step by step

### 1. Put this repo on GitHub (MacBook)

Create a public repo `homelab-gitea` on GitHub with no README ticked. Then:

```sh
cd ~/code/homelab-gitea
```
```sh
git remote add origin https://github.com/<github-user>/homelab-gitea.git
```
```sh
git push -u origin main
```

On GitHub: Settings > Security, turn on secret scanning and push protection.

### 2. Prep the Mac mini (System Settings)

- Energy: **Prevent automatic sleeping when the display is off** and **Start up automatically after a power failure**.
- FileVault on (see step 11 for what that means for restarts).
- General > Sharing: **Remote Login** on, so you can SSH in from the MacBook.

### 3. Install OrbStack (Mac mini)

```sh
brew install --cask orbstack
```

Open OrbStack, choose **Docker**, approve the admin prompt, turn on **Start at login**. Check:

```sh
docker run --rm hello-world
```

### 4. Install Tailscale (Mac mini)

```sh
brew install --cask tailscale-app
```
```sh
open -a Tailscale
```

Sign in with the same account as your other devices, turn on **Run at login**. If `tailscale` isn't found in Terminal:

```sh
echo 'alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"' >> ~/.zshrc && source ~/.zshrc
```

Admin console > **DNS**: MagicDNS on, then **HTTPS Certificates** on. Get the Mac mini's name:

```sh
tailscale status --json | grep DNSName
```

It prints the name with a dot at the end. **Leave the dot off.**

### 5. Configure Gitea (Mac mini)

```sh
git clone https://github.com/<github-user>/homelab-gitea.git ~/homelab/gitea
```
```sh
cd ~/homelab/gitea
```
```sh
cp .env.example .env
```
```sh
sed -i '' "s/^DB_PASSWORD=.*/DB_PASSWORD=$(openssl rand -hex 24)/" .env
```
```sh
nano .env
```

Set `GITEA_DOMAIN=<GITEA_DOMAIN>` (no trailing dot) and `TZ` (e.g. `Asia/Taipei`). Save with Ctrl-O, Enter, Ctrl-X. Only then continue:

```sh
docker compose config | grep -E "host_ip|ROOT_URL"
```

Expect `host_ip: 127.0.0.1` and `ROOT_URL: https://<GITEA_DOMAIN>/`.

### 6. Start Gitea (Mac mini)

```sh
docker compose up -d
```
```sh
docker compose logs -f server
```

Ctrl-C once it's listening. After any `.env` change:

```sh
docker compose up -d --force-recreate
```

### 7. HTTPS with Tailscale Serve (Mac mini)

```sh
tailscale serve --bg 3000
```

The first time it prints a link to enable Serve for the tailnet: open it, approve, run again. Check:

```sh
tailscale serve status
```

### 8. Finish the setup page (browser on the tailnet)

Open `https://<GITEA_DOMAIN>/` **immediately**; it's open to anyone who reaches it until you click Install.

- Database: PostgreSQL, host `db:5432`, user `gitea`, database `gitea`, password pre-filled from `.env`.
- Base URL shows `https://` + the Tailscale name; SSH port 222.
- Optional settings: **Disable self-registration**, **Require sign-in to view pages**.
- Create the admin account, then **Install Gitea**.

No admin account got created? From the Mac mini (prints a password):

```sh
docker exec -u git gitea gitea admin user create --admin --username <gitea-user> --email <email> --random-password
```

### 9. Lock down and SSH (browser + MacBook)

Gitea > Settings > Security: turn on **Two-Factor Authentication**, save the scratch code.

On the MacBook, a key just for Gitea:

```sh
ssh-keygen -t ed25519 -f ~/.ssh/gitea_ed25519 -C "macbook-gitea"
```
```sh
pbcopy < ~/.ssh/gitea_ed25519.pub
```

Gitea > Settings > SSH / GPG Keys > Add Key, name it `macbook-gitea`. Add to `~/.ssh/config`:

```
Host gitea
  HostName <GITEA_DOMAIN>
  Port 222
  User git
  IdentityFile ~/.ssh/gitea_ed25519
  IdentitiesOnly yes
```

Test (answer `yes` to the fingerprint; it greets you by username):

```sh
ssh -T gitea
```

### 10. First push (MacBook)

Create a private repo `test` in Gitea, then:

```sh
git clone gitea:<gitea-user>/test.git ~/code/test
```
```sh
cd ~/code/test && echo "hello from the MacBook" >> README.md
```
```sh
git add README.md && git commit -m "First push over SSH"
```
```sh
git push -u origin main
```

### 11. Backup and restart test (MacBook, over SSH)

```sh
ssh <mac-user>@<GITEA_DOMAIN>
```
```sh
cd ~/homelab/gitea && sed -i '' "s|^BACKUP_DIR=.*|BACKUP_DIR=$HOME/homelab/backups|" .env
```
```sh
./scripts/backup.sh
```

Ends with "Backup done". A plain restart stops at the FileVault unlock screen with no network until someone logs in at the Mac mini. For planned restarts:

```sh
sudo fdesetup authrestart
```

Once the user is logged in, OrbStack, the containers (`restart: always`) and Tailscale Serve all come back on their own.

## Problems we hit and fixes

| Symptom | Cause | Fix |
| --- | --- | --- |
| Push to GitHub failed with a connection reset during sign-in | Network path to GitHub interrupted, likely a VPN or Tailscale exit node | Retry with VPN / exit node off, `gh auth login` again, then `git push` |
| Commands ran before `nano` closed, or long lines broke | A whole block pasted at once | One command at a time; finish `nano` first |
| Gitea links pointed at `...ts.net./` | `GITEA_DOMAIN` copied from `DNSName` with its trailing dot | Remove the dot, `docker compose up -d --force-recreate` |
| `.env` changes had no effect | Running containers keep old settings | `docker compose up -d --force-recreate` |
| `tailscale serve` refused to run | Serve not enabled for the tailnet | Open the printed link, approve, rerun; HTTPS Certificates on too |
| `tailscale: command not found` | App CLI not on PATH | Alias from step 4, or enable the CLI in the app |
| SSH asked for a forgotten passphrase | Old `id_ed25519` key | Dedicated `gitea_ed25519` + `IdentityFile` + `IdentitiesOnly yes` |
| `Permission denied (publickey)` | Key not in Gitea yet, or wrong key offered | Add the `.pub` in Gitea; check the `Host gitea` block |
| `git commit -am`: "nothing added to commit but untracked files present" | Empty repo, README.md untracked; `-a` only covers tracked files | `git add README.md`, commit, `git push -u origin main` |
| No Gitea and no SSH after a restart | FileVault waits at the unlock screen, no network | Log in at the Mac mini; use `sudo fdesetup authrestart` for planned restarts |

## Everyday commands (Mac mini, in `~/homelab/gitea`)

| Task | Command |
| --- | --- |
| Is it running? | `docker compose ps` |
| Logs | `docker compose logs -f server` |
| Back up | `./scripts/backup.sh` |
| Apply `.env` changes | `docker compose up -d --force-recreate` |
| Check HTTPS | `tailscale serve status` |
| Planned restart | `sudo fdesetup authrestart` |
| Upgrade Gitea (back up first, edit the image tag) | `docker compose pull && docker compose up -d` |

Never change the Postgres major version (18); only bump the Gitea image.
