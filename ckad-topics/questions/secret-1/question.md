# secret-1 — Secret from literals → env vars with different names

**Namespace:** `secret-1`

## Task

1. Create a Secret named `db-credentials` in namespace `secret-1` with these keys:
   - `DB_USER` = `appadmin`
   - `DB_PASSWORD` = `S3cr3t-Pa55`
2. Create a Pod named `api-server` (image `nginx:1.25-alpine`) in the same namespace that exposes
   the Secret values as environment variables **with different names**:
   - env var `DATABASE_USER` ← key `DB_USER`
   - env var `DATABASE_PASSWORD` ← key `DB_PASSWORD`

> Secret names and keys are case-sensitive.
