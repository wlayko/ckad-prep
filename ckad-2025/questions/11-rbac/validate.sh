#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "ServiceAccount exists" k get sa/log-reader
check "Role grants only get and list on pods/log" spec role/logrole '
  (.rules | length) > 0 and all(.rules[]; .apiGroups == [""] and .resources == ["pods/log"] and
    (.resourceNames // []) == [] and (.nonResourceURLs // []) == []) and
    ([.rules[].verbs[]] | unique) == ["get","list"]'
check "RoleBinding grants logrole to log-reader" spec rolebinding/logrb '
  .roleRef.kind == "Role" and .roleRef.name == "logrole" and
  (.subjects | length) == 1 and any(.subjects[]; .kind == "ServiceAccount" and
    .name == "log-reader" and (.namespace // $ns) == $ns)' --arg ns "$NS"
for verb in get list; do
  check "ServiceAccount can $verb pods/log" k auth can-i "$verb" pods --subresource=log --as="system:serviceaccount:$NS:log-reader"
done
check "Pod uses log-reader for the original API request" spec pod/broken '
  .spec.serviceAccountName == "log-reader" and .spec.restartPolicy == "OnFailure" and
  any(.spec.containers[]; .image == "registry.k8s.io/kubectl:v1.32.0" and
    (((.command // []) + (.args // [])) | .[-3:] == ["get","--raw",$path]))' \
  --arg path "/api/v1/namespaces/$NS/pods/writer/log"
read_logs() {
  k wait --for=jsonpath='{.status.phase}'=Succeeded pod/broken --timeout=60s &&
    k logs broken | grep -Fx writer-online
}
check "API request completed and returned the writer log" read_logs
score
