# rollout-2 — Roll back a broken rollout to a specific revision

**Namespace:** `rollout-2`

The latest update of Deployment `checkout` is stuck.

## Task

1. Find out why the rollout of `checkout` does not complete.
2. Roll the Deployment back to the revision whose change-cause is **`release 2.0`**.
3. Write the number of the revision you rolled back to into `/opt/ckad/rollout-2/revision.txt`.
4. Make sure all replicas are available again.
