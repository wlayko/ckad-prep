# 07-canary — Split traffic between stable and canary releases

**Namespace:** `ckad25-07`

The `web` Service currently selects only the stable track. Keep Deployment
`main` at three Ready replicas of `nginx:1.14`. Add Deployment `canary` with
one Ready replica of `nginx:1.16`. Both sets of Pods must carry `app=web`.
Use distinct `track=stable` and `track=canary` Deployment selectors to prevent
overlap. Make the existing Service select all four Pods on port 80.
