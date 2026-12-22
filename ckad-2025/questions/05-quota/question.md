# 05-quota — Apply namespace resource defaults

**Namespace:** `team1`

Create namespace `team1` and label it `ckad-practice-pack=05-quota` for cleanup.
Give the namespace a ResourceQuota of two Pods. Create a container LimitRange
with a default CPU request of `100m`, default CPU limit of `200m`, default
memory limit of `128Mi` and maximum memory limit of `256Mi`. Choose the object
names. Leave room in the quota for the grader to dry-run a Pod.
