# podman-2 — Write a Containerfile from a spec, custom file name, OCI archive

**Tools:** `podman` (or `docker`)

The script `/opt/ckad/podman-2/src/app.sh` exists.

## Task

1. Create the file **`/opt/ckad/podman-2/src/Containerfile.prod`** that:
   - uses the base image `docker.io/library/alpine:3.20`
   - sets the label `maintainer=ckad@example.com`
   - sets the environment variable `APP_ENV=production`
   - copies `app.sh` to `/usr/local/bin/app.sh` and makes it executable
   - runs as user ID **`1001`**
   - uses `/usr/local/bin/app.sh` as the **entrypoint**
2. Build it (context `/opt/ckad/podman-2/src`, file `Containerfile.prod`) with **two** tags:
   `ckad-api:2.0.1` and `ckad-api:latest`.
3. Save `ckad-api:2.0.1` in **OCI archive** format to `/opt/ckad/podman-2/ckad-api-2.0.1.tar`.
