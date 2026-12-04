# homelab-gitea

A private, GitHub-style Git server running on a Mac mini at home. Reachable only over my own Tailscale network, with HTTPS, Git over SSH, and nothing opened on the router.

It is the base for a spec-first workflow where an AI coding agent picks up tickets from this server and opens pull requests I review.

**Status:** v0.1, Phase 1 (server up). See [CHANGELOG.md](CHANGELOG.md).

## How it fits together

```mermaid
flowchart LR
  subgraph Home["Home network (no open ports)"]
    subgraph Mini["Mac mini M4 Pro, 64 GB"]
      TS["Tailscale Serve<br/>HTTPS :443"]
      subgraph Orb["OrbStack (Docker)"]
        G["Gitea 28.4<br/>web 127.0.0.1:3000<br/>SSH :222"]
        P[("PostgreSQL 18")]
      end
      TS --> G
      G --> P
    end
    SSD[("External SSD<br/>nightly backup")]
  end
  MB["MacBook Pro<br/>git push / Claude Code"] -- "SSH :222 over Tailscale" --> G
  IP["iPad / iPhone<br/>browser"] -- "HTTPS over Tailscale" --> TS
  G -. "push mirror (Phase 2)" .-> GH["GitHub<br/>public mirror"]
  Mini -. "backup.sh" .-> SSD
```

## Why it's built this way

| Decision | Why |
|---|---|
| Self-hosted Gitea, not just GitHub | I own the server, the data and the agent's account. GitHub is only a public mirror. |
| OrbStack instead of Docker Desktop | Lighter and faster on Apple silicon, free for personal use. |
| Tailscale Serve for HTTPS | Real certificate, private network, zero router changes. Nothing is reachable from the internet. |
| Web port bound to `127.0.0.1` | The only way to the web UI is through Tailscale, so it is always HTTPS. |
| Official compose file + override | `docker-compose.yml` is Gitea's example untouched; all my changes are in `docker-compose.override.yml`, so upgrades are easy to diff. |
| Secrets in `.env` only | `.env` is gitignored; `.env.example` holds fake values. |
| PostgreSQL pinned to 18 | Only the Gitea image gets bumped. A Postgres major upgrade needs a dump and restore. |

## Run it

On the Mac mini, with OrbStack and Tailscale installed:

```sh
git clone https://github.com/<you>/homelab-gitea.git ~/homelab/gitea
cd ~/homelab/gitea
cp .env.example .env
sed -i '' "s/^DB_PASSWORD=.*/DB_PASSWORD=$(openssl rand -hex 24)/" .env
open -e .env                     # set GITEA_DOMAIN, TZ, BACKUP_DIR
docker compose config            # check the merged config
docker compose up -d
tailscale serve --bg 3000        # HTTPS at https://<GITEA_DOMAIN>/
```

Then open `https://<GITEA_DOMAIN>/` straight away and finish the setup page (database host is `db:5432`). Full walkthrough with every problem hit: [docs/RUNBOOK.md](docs/RUNBOOK.md).

Clone over SSH:

```sh
git clone ssh://git@<GITEA_DOMAIN>:222/<user>/<repo>.git
```

## Back up

```sh
./scripts/backup.sh
```

Dumps the database, briefly stops Gitea, archives the data folder (including `app.ini`, which holds the secret key), and keeps 14 days on the external SSD. Phase 2 adds encryption with restic, a nightly launchd job, and a tested restore.

## Repo layout

```
docker-compose.yml           Gitea's official PostgreSQL example, pinned
docker-compose.override.yml  My home-lab changes
.env.example                 Fake values; copy to .env
scripts/backup.sh            Database + data backup
docs/spec.md                 What this project must do, and won't
docs/tickets/                One file per buildable step
docs/journal/                Write-ups: what broke and how I fixed it
```

## Roadmap

- [x] Phase 1: Gitea on the Mac mini, HTTPS via Tailscale, SSH push
- [ ] Phase 2: Push mirrors to GitHub, encrypted nightly backups, restore drill
- [ ] Phase 3: Claude Code works Gitea issues through the Gitea MCP server (bot account)
- [ ] Phase 4: spec-first project template
- [ ] Phase 5: podcast pipeline, first real run
