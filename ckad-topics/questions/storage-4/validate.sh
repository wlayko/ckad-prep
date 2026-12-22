#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=storage-4; P=pod/web-logger
m() { jp $NS $P "{.spec.containers[?(@.name==\"$1\")].volumeMounts[?(@.name==\"$2\")].$3}"; }
section "Volumes"
expect_match "html is an emptyDir"                  "$(jp $NS $P '{.spec.volumes[?(@.name=="html")].emptyDir}')" '^\{.*\}$'
expect "conf comes from ConfigMap nginx-conf"       "$(jp $NS $P '{.spec.volumes[?(@.name=="conf")].configMap.name}')" "nginx-conf"
section "Mounts"
expect "content: html at /work"                     "$(m content html mountPath)" "/work"
expect "web: html at /usr/share/nginx/html"         "$(m web html mountPath)" "/usr/share/nginx/html"
expect "web: html mount is readOnly"                "$(m web html readOnly)" "true"
expect "web: conf at /etc/nginx/conf.d/default.conf" "$(m web conf mountPath)" "/etc/nginx/conf.d/default.conf"
expect "web: conf uses subPath default.conf"        "$(m web conf subPath)" "default.conf"
section "Runtime"
check  "Pod is Ready (2/2)"                         pod_ready $NS web-logger
sleep 6
IP=$(jp $NS $P '{.status.podIP}')
expect_match "http://<pod-ip>:8080 returns the date" "$(http_probe $NS "http://$IP:8080")" '[0-9]{2}:[0-9]{2}:[0-9]{2}'
check_not "web cannot write to the html volume"     kexec_c $NS web-logger web touch /usr/share/nginx/html/x
summary
