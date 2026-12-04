# 05 Lock it down and push over SSH

**Goal:** 2FA on, MacBook can clone and push over SSH.

## Steps
1. Gitea > avatar > Settings > Security: enable **Two-factor authentication** (use your authenticator app). Save the scratch code.
2. On the MacBook:
   ```sh
   ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -C "macbook"
   pbcopy < ~/.ssh/id_ed25519.pub
   ```
   Gitea > Settings > SSH / GPG Keys > Add Key, paste.
3. In Gitea, create a private repo `test` with a README.
4. On the MacBook:
   ```sh
   git clone ssh://git@<GITEA_DOMAIN>:222/<user>/test.git
   cd test && echo "hello from the MacBook" >> README.md
   git commit -am "First push over SSH" && git push
   ```
5. Optional, so you can type `git clone gitea:<user>/test.git`: add to `~/.ssh/config`
   ```
   Host gitea
     HostName <GITEA_DOMAIN>
     Port 222
     User git
   ```

## Acceptance criteria
- [ ] 2FA on.
- [ ] The push shows in the Gitea web UI.
- [ ] Restart the Mac mini: Gitea comes back on its own.
- [ ] `./scripts/backup.sh` finishes and prints "Backup done".

## Blocked by
04
