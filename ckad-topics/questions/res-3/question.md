# res-3 — LimitRange defaults and a ResourceQuota you create

**Namespace:** `res-3`

## Task

1. Create a LimitRange `container-defaults` in namespace `res-3` for **containers**:
   - default **limit**: cpu `500m`, memory `256Mi`
   - default **request**: cpu `100m`, memory `64Mi`
   - **max**: cpu `1`, memory `512Mi`
2. Create a ResourceQuota `res-3-quota` with: `pods: 5`, `requests.cpu: 2`, `requests.memory: 2Gi`,
   `limits.cpu: 4`, `limits.memory: 4Gi`.
3. Create a Pod `defaults-test` (image `nginx:1.25-alpine`) **without** any resources and check that it
   received the defaults.
4. Try to create a Pod `too-big` (image `nginx:1.25-alpine`) with a cpu limit of `2`. It must be rejected:
   save the error message to `/opt/ckad/res-3/rejected.txt`.
