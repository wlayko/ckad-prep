#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secret-4
section "Secret untouched"
expect "Secret mysql-auth not modified / recreated" \
       "$(jp $NS secret/mysql-auth '{.metadata.uid} {.metadata.resourceVersion}')" "$(cat "$QDATA/.secret-id" 2>/dev/null)"
section "Deployment"
C='{.spec.template.spec.containers[0]'
expect "DB_USERNAME → secret mysql-auth"   "$(jp $NS deploy/inventory "$C.env[?(@.name==\"DB_USERNAME\")].valueFrom.secretKeyRef.name}")" "mysql-auth"
expect "DB_USERNAME → key Username"        "$(jp $NS deploy/inventory "$C.env[?(@.name==\"DB_USERNAME\")].valueFrom.secretKeyRef.key}")" "Username"
expect "DB_PASSWORD → secret mysql-auth"   "$(jp $NS deploy/inventory "$C.env[?(@.name==\"DB_PASSWORD\")].valueFrom.secretKeyRef.name}")" "mysql-auth"
expect "DB_PASSWORD → key Password"        "$(jp $NS deploy/inventory "$C.env[?(@.name==\"DB_PASSWORD\")].valueFrom.secretKeyRef.key}")" "Password"
check  "all replicas available"            deploy_ready $NS inventory
P=$(pod_of $NS app=inventory)
expect "DB_USERNAME inside the pod"        "$(kexec $NS "$P" printenv DB_USERNAME)" "dbadmin"
expect "DB_PASSWORD inside the pod"        "$(kexec $NS "$P" printenv DB_PASSWORD)" "Ch4ngeMe-42"
summary
