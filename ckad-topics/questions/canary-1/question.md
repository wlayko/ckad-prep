# canary-1 — Canary with a shared label: 80 / 20 split

**Namespace:** `canary-1`

Deployment `web-stable` (4 replicas, labels `app=web,track=stable`, env `VERSION=v1`) is exposed by
Service `web-svc`. Its manifest is at `/opt/ckad/canary-1/web-stable.yaml`.

## Task

1. Create a Deployment `web-canary` that is identical to `web-stable` except:
   - **1** replica
   - labels `app=web,track=canary` (selector and Pod template)
   - env `VERSION=v2`
2. Change Service `web-svc` so that it sends traffic to **both** the stable and the canary Pods
   (≈ 80 % stable / 20 % canary). Do not change `web-stable`.
3. Verify from a temporary Pod that both versions answer on `http://web-svc`.
