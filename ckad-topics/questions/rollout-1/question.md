# rollout-1 — Update an image, record the change-cause, check status and history

**Namespace:** `rollout-1`

Deployment `webapp` runs `nginx:1.24-alpine` (container name `nginx`).

## Task

1. Update the image of container `nginx` to **`nginx:1.25-alpine`**.
2. Record the change-cause of this new revision as **`upgrade to nginx 1.25`**.
3. Wait until the rollout has finished.
4. Save the output of `kubectl rollout history` for this Deployment to `/opt/ckad/rollout-1/history.txt`.
