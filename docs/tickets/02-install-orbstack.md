# 02 Install OrbStack

**Goal:** Docker runs on the Mac mini.

## Steps
1. Download from https://orbstack.dev, drag to Applications, open it, choose **Docker**.
2. OrbStack Settings: turn on **Start at login**.
3. Terminal:
   ```sh
   docker run --rm hello-world
   docker compose version
   ```

## Acceptance criteria
- [ ] `hello-world` prints "Hello from Docker!"
- [ ] `docker compose version` prints v2.24 or newer (needed for `!override` in the override file).

## Blocked by
01
