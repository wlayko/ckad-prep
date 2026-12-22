# storage-4 — Volume mounts: shared emptyDir (sidecar), ConfigMap file with subPath

**Namespace:** `storage-4`

ConfigMap `nginx-conf` (key `default.conf`) contains an nginx server config that listens on port **8080**.

## Task

Create a Pod `web-logger` in namespace `storage-4` with:

- a volume `html` of type `emptyDir`, and a volume `conf` from ConfigMap `nginx-conf`
- container **`content`** (`busybox:1.36`) running
  `sh -c 'while true; do date > /work/index.html; sleep 5; done'` with `html` mounted at `/work`
- container **`web`** (`nginx:1.25-alpine`) with:
  - `html` mounted **read-only** at `/usr/share/nginx/html`
  - **only** the key `default.conf` mounted as the single file `/etc/nginx/conf.d/default.conf`
    (use `subPath`, do not hide other files in that directory)

`http://<pod-ip>:8080` must return the current date.
