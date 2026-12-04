# 05 Lock it down and push over SSH

**Goal:** 2FA on, MacBook can clone and push over SSH.

## Steps
1. Gitea > avatar > Settings > Security: enable **Two-factor authentication** (use your authenticator app). Save the scratch code.
2. On the MacBook, make a dedicated key for Gitea (avoids clashing with older keys or forgotten passphrases):
   ```sh
   ssh-keygen -t ed25519 -f ~/.ssh/gitea_ed25519 -C "macbook-gitea"
   pbcopy < ~/.ssh/gitea_ed25519.pub
   ```
   Gitea > Settings > SSH / GPG Keys > Add Key, paste.
3. In Gitea, create a private repo `test` with a README.
4. On the MacBook:
   ```sh
   git clone ssh://git@<GITEA_DOMAIN>:222/<user>/test.git
   cd test && echo "hello from the MacBook" >> README.md
   git commit -am "First push over SSH" && git push
   ```
5. So you can type `git clone gitea:<user>/test.git`, add to `~/.ssh/config`:
   ```
   Host gitea
     HostName <GITEA_DOMAIN>
     Port 222
     User git
     IdentityFile ~/.ssh/gitea_ed25519
     IdentitiesOnly yes
   ```
   Check with `ssh -T gitea`; it should greet you by your Gitea username.

## Acceptance criteria
- [ ] 2FA on.
- [ ] The push shows in the Gitea web UI.
- [ ] Restart the Mac mini: Gitea comes back on its own.
- [ ] `./scripts/backup.sh` finishes and prints "Backup done".

## Blocked by
04
