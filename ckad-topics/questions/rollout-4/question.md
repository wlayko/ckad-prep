# rollout-4 — Pause, batch several changes, resume (exactly one new revision)

**Namespace:** `rollout-4`

Deployment `frontend` runs `nginx:1.24-alpine` (container `nginx`) and is at revision 1.

## Task

Apply **all** of the following changes so that they produce **exactly one** new revision (revision 2):

- image `nginx:1.25-alpine`
- environment variable `FEATURE_FLAG=new-ui`
- resource requests `cpu: 50m`, `memory: 64Mi`

Hint: pause the rollout first, and make sure the Deployment is not left paused.
