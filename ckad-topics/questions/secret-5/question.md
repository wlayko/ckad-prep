# secret-5 — Decode an existing Secret and build a new one with stringData

**Namespace:** `secret-5`

## Task

1. Secret `legacy-app-secret` exists in namespace `secret-5`. Write the **decoded** value of its key
   `api-token` to the file `/opt/ckad/secret-5/token.txt` (only the value).
2. Write a manifest `/opt/ckad/secret-5/secret-v2.yaml` for a Secret named `app-secret-v2` that uses
   **`stringData`** (plain text, not base64) with these keys, and apply it:
   - `api-token` = the same token value as in step 1
   - `environment` = `staging`
3. Create a Pod `token-checker` (image `busybox:1.36`, command `sleep 3600`) with:
   - env var `TOKEN` ← key `api-token` of `app-secret-v2`
   - env var `ENVIRONMENT` ← key `environment` of `app-secret-v2`
