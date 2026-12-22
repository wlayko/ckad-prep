#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secret-2
section "Secret"
check      "Secret payment-config exists"            exists $NS secret/payment-config
expect_set "Secret has exactly the 3 keys from the env file" \
           "$(kubectl -n $NS get secret payment-config -o go-template='{{range $k,$v := .data}}{{$k}} {{end}}' 2>/dev/null)" \
           "API_KEY API_ENDPOINT LOG_LEVEL"
expect     "API_KEY value"                           "$(secret_val $NS payment-config API_KEY)" "ak-7f3e9c21"
expect     "API_ENDPOINT value"                      "$(secret_val $NS payment-config API_ENDPOINT)" "https://api.payments.internal"
section "Deployment"
expect     "container api uses envFrom.secretRef payment-config" \
           "$(jp $NS deploy/payment-api '{.spec.template.spec.containers[?(@.name=="api")].envFrom[*].secretRef.name}')" "payment-config"
expect     "envFrom prefix is PAY_" \
           "$(jp $NS deploy/payment-api '{.spec.template.spec.containers[?(@.name=="api")].envFrom[?(@.secretRef.name=="payment-config")].prefix}')" "PAY_"
check      "Deployment rolled out (all replicas available)" deploy_ready $NS payment-api
P=$(pod_of $NS app=payment-api)
expect     "PAY_API_KEY inside a pod"                "$(kexec $NS "$P" printenv PAY_API_KEY)" "ak-7f3e9c21"
expect     "PAY_LOG_LEVEL inside a pod"              "$(kexec $NS "$P" printenv PAY_LOG_LEVEL)" "info"
summary
