#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secret-1
section "Secret"
check  "Secret db-credentials exists"            exists $NS secret/db-credentials
expect "Secret type is Opaque"                   "$(jp $NS secret/db-credentials '{.type}')" "Opaque"
expect "DB_USER = appadmin"                      "$(secret_val $NS db-credentials DB_USER)" "appadmin"
expect "DB_PASSWORD = S3cr3t-Pa55"               "$(secret_val $NS db-credentials DB_PASSWORD)" "S3cr3t-Pa55"
section "Pod"
check  "Pod api-server is Ready"                 pod_ready $NS api-server
expect "Pod image is nginx:1.25-alpine"          "$(jp $NS pod/api-server '{.spec.containers[0].image}')" "nginx:1.25-alpine"
expect "DATABASE_USER → secret db-credentials"   "$(jp $NS pod/api-server '{.spec.containers[0].env[?(@.name=="DATABASE_USER")].valueFrom.secretKeyRef.name}')" "db-credentials"
expect "DATABASE_USER → key DB_USER"             "$(jp $NS pod/api-server '{.spec.containers[0].env[?(@.name=="DATABASE_USER")].valueFrom.secretKeyRef.key}')" "DB_USER"
expect "DATABASE_PASSWORD → key DB_PASSWORD"     "$(jp $NS pod/api-server '{.spec.containers[0].env[?(@.name=="DATABASE_PASSWORD")].valueFrom.secretKeyRef.key}')" "DB_PASSWORD"
expect "printenv DATABASE_USER inside the pod"   "$(kexec $NS api-server printenv DATABASE_USER)" "appadmin"
expect "printenv DATABASE_PASSWORD inside the pod" "$(kexec $NS api-server printenv DATABASE_PASSWORD)" "S3cr3t-Pa55"
summary
