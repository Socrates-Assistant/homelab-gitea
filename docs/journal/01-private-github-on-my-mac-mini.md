# I put a private GitHub on my Mac mini

_Draft. Fill in as you go. 300 to 600 words. Take screenshots while it's fresh._

## What I set out to do

## What I built

## What broke
<!-- Notes from the build, rewrite in your own words -->
- I pasted a whole block of commands at once, so everything after `nano .env` ran before I had saved the file.
- A trailing dot in `GITEA_DOMAIN` (`...ts.net.`) ended up in Gitea's URLs.
- SSH push failed with my old key because I didn't remember its passphrase.

## How I fixed it
- Ran commands one at a time, editing `.env` first and checking with `docker compose config`.
- Removed the dot and recreated the containers: `docker compose up -d --force-recreate`.
- Made a dedicated key (`~/.ssh/gitea_ed25519`), added it to Gitea, and pinned it in `~/.ssh/config` with `IdentityFile` + `IdentitiesOnly yes`.

## What I'd do differently
