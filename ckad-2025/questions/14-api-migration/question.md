# 14-api-migration — Migrate a legacy Deployment manifest

**Namespace:** `ckad25-14`

Setup placed an obsolete manifest at `work/14-api-migration/legacy.yaml`.
Edit that file so it passes strict API validation on this cluster. Migrate it
to `apps/v1`, add the required matching selector for `app=legacy`, remove
`rollbackTo`, and correct the type of `paused` (or omit it to enable rollouts).
Apply the edited file. Preserve the name, namespace, image and two replicas.
