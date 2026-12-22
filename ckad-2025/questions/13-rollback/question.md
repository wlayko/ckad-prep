# 13-rollback — Roll out an image and undo the update

**Namespace:** `ckad25-13`

Record the current `nginx` image of Deployment `web`. Update it to `nginx:1.23`
and wait for that rollout to complete. Then undo the rollout and wait for the
original image to become available again. Keep the Deployment and its rollout
history so both revisions can be graded.
