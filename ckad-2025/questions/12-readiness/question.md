# 12-readiness — Gate traffic on an HTTP readiness check

**Namespace:** `ckad25-12`

The `nginx` container in Deployment `web` already serves `/ready`. Configure
an HTTP readiness probe for that path on port `80` with an initial delay of
five seconds. Keep the supplied endpoint and verify the updated Pod is Ready.
