# secret-4 — Troubleshoot: Deployment stuck in CreateContainerConfigError

**Namespace:** `secret-4`

The Pods of Deployment `inventory` never start. The database credentials are stored in the existing
Secret `mysql-auth`.

## Task

1. Find out why the Pods of `inventory` do not start.
2. Fix the **Deployment** so that the container gets:
   - env var `DB_USERNAME` ← the username stored in Secret `mysql-auth`
   - env var `DB_PASSWORD` ← the password stored in Secret `mysql-auth`
3. All replicas must be running.

**Do not modify, delete or recreate the Secret `mysql-auth`.**
