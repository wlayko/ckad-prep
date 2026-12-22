# secret-3 — Mount a Secret as files (items, custom paths, defaultMode)

**Namespace:** `secret-3`

Files are prepared in `/opt/ckad/secret-3/`: `credentials.json` and `ca.pem`.

## Task

1. Create a generic Secret named `app-files` in namespace `secret-3` with two keys:
   - key `credentials.json` with the content of `/opt/ckad/secret-3/credentials.json`
   - key `ca.crt` with the content of `/opt/ckad/secret-3/ca.pem`  (note: the key name differs from the file name)
2. Create a Pod named `file-consumer` (image `busybox:1.36`, command `sleep 3600`) that mounts the Secret
   **read-only** at `/etc/app/secrets` so that:
   - key `credentials.json` appears as file `/etc/app/secrets/creds/app.json`
   - key `ca.crt` appears as file `/etc/app/secrets/ca.crt`
   - the files have permission mode `0400`
