#!/usr/bin/env bash
# Validates a SystemLink Enterprise deployment after an update.
# Usage: validate-update.sh -r <release> -n <namespace> -H <hostname[,hostname...]> [-H <hostname>] [-c <ca-bundle.pem>] [-d <expiry-warning-days>] [-k <kube-context>] [-w <seconds>] [-t <helm-test-timeout>]
# Requires: kubectl, helm, openssl. Exits non-zero if any check fails.
set -u

usage="Usage: $0 -r <release> -n <namespace> -H <hostname[,hostname...]> [-H <hostname>] [-c <ca-bundle.pem>] [-d <days>] [-k <kube-context>] [-w <seconds>] [-t <helm-test-timeout>]"
release="" namespace="" cabundle="" kube_context="" warn_days=30 wait_secs=60 helm_timeout=5m
hosts=()
while getopts "r:n:H:c:d:k:w:t:" opt; do
  case "$opt" in
    w) wait_secs=$OPTARG ;;
    t) helm_timeout=$OPTARG ;;
    r) release=$OPTARG ;;
    n) namespace=$OPTARG ;;
    H) IFS=',' read -r -a _h <<< "$OPTARG"; hosts+=("${_h[@]}") ;;
    c) cabundle=$OPTARG ;;
    d) warn_days=$OPTARG ;;
    k) kube_context=$OPTARG ;;
    *) echo "$usage" >&2; exit 2 ;;
  esac
done
if [ -z "$release" ] || [ -z "$namespace" ] || [ "${#hosts[@]}" -eq 0 ]; then
  echo "$usage" >&2
  exit 2
fi

kubectl_ctx=() helm_ctx=()
if [ -n "$kube_context" ]; then
  kubectl_ctx=(--context "$kube_context")
  helm_ctx=(--kube-context "$kube_context")
fi

failures=0
fail() { echo "FAIL: $*"; failures=$((failures + 1)); }
pass() { echo "PASS: $*"; }

echo "== Settings"
echo "Release:      $release"
echo "Namespace:    $namespace"
echo "Kube context: ${kube_context:-<current context>}"
echo "Hosts:        ${hosts[*]}"
echo "CA bundle:    ${cabundle:-<system trust store>}"
echo "Pod wait:     ${wait_secs}s  Helm test timeout: ${helm_timeout}  Expiry warning: ${warn_days} days"
echo "Started:      $(date)"

echo "== Cluster connectivity"
if ! kubectl_ver=$(kubectl version ${kubectl_ctx[@]+"${kubectl_ctx[@]}"} --request-timeout=15s 2>&1); then
  fail "Unable to reach the cluster. Check your AWS login and kube context:"; echo "$kubectl_ver"
else
  pass "Connected to the cluster"
fi

echo "== Helm tests"
echo "Running 'helm test $release' (timeout $helm_timeout). Helm waits for each test pod to finish, so this step can take several minutes with no output until it completes."
if helm test "$release" ${helm_ctx[@]+"${helm_ctx[@]}"} --namespace "$namespace" --timeout "$helm_timeout" --logs; then
  pass "Helm tests succeeded"
else
  fail "One or more Helm tests failed. Review the logs above."
fi

echo "== Pod status"
# Terminating pods are expected while a rollout replaces them, so they are not counted. Retry until the timeout to let rollouts settle.
pod_deadline=$((SECONDS + wait_secs))
pod_error=""
while :; do
  if ! pod_list=$(kubectl get pods ${kubectl_ctx[@]+"${kubectl_ctx[@]}"} --namespace "$namespace" --no-headers 2>&1); then
    pod_error=$pod_list; break
  fi
  bad_pods=$(echo "$pod_list" | awk '$3 != "Running" && $3 != "Completed" && $3 != "Terminating" {print $1 " (" $3 ")"}')
  [ -z "$bad_pods" ] && break
  [ "$SECONDS" -ge "$pod_deadline" ] && break
  echo "Waiting for pods to settle ($((pod_deadline - SECONDS))s left). Not ready:"; echo "$bad_pods" | sed 's/^/  /'
  sleep 5
done
if [ -n "$pod_error" ]; then
  fail "Unable to list pods in namespace $namespace:"; echo "$pod_error"
elif [ -z "$pod_list" ]; then
  fail "No pods found in namespace $namespace"
elif [ -n "$bad_pods" ]; then
  fail "Pods not Running or Completed:"; echo "$bad_pods"
else
  pass "All pods are Running or Completed"
fi

echo "== Container security contexts"
# In a jsonpath range, "$" is the root list rather than the current pod, so pod-level fields are always empty.
# A go-template variable keeps the pod in scope. Each line is: pod|container|pod runAsNonRoot|container runAsNonRoot|allowPrivilegeEscalation
# A container-level runAsNonRoot overrides the pod-level value. Unset fields print as "<no value>".
ctx_template='{{range .items}}{{$p := .}}{{range .spec.containers}}{{$p.metadata.name}}|{{.name}}|{{with $p.spec.securityContext}}{{.runAsNonRoot}}{{end}}|{{with .securityContext}}{{.runAsNonRoot}}|{{.allowPrivilegeEscalation}}{{else}}<no value>|<no value>{{end}}{{"\n"}}{{end}}{{range .spec.initContainers}}{{$p.metadata.name}}|{{.name}}|{{with $p.spec.securityContext}}{{.runAsNonRoot}}{{end}}|{{with .securityContext}}{{.runAsNonRoot}}|{{.allowPrivilegeEscalation}}{{else}}<no value>|<no value>{{end}}{{"\n"}}{{end}}{{end}}'
if ! ctx_list=$(kubectl get pods ${kubectl_ctx[@]+"${kubectl_ctx[@]}"} --namespace "$namespace" -o go-template="$ctx_template" 2>&1); then
  fail "Unable to read pod security contexts:"; echo "$ctx_list"
else
  bad_ctx=$(echo "$ctx_list" | awk -F'|' 'NF >= 5 { nonroot = ($4 == "true" || $4 == "false") ? $4 : $3; if (nonroot != "true" || $5 != "false") print $1 "/" $2 }')
  if [ -n "$bad_ctx" ]; then
    fail "Containers that do not set runAsNonRoot=true and allowPrivilegeEscalation=false:"; echo "$bad_ctx"
  else
    pass "All containers run as non-root without privilege escalation"
  fi
fi

check_tls() {
  local host=$1 verify_args result cert
  echo "== TLS certificate: $host"
  verify_args=(-servername "$host" -connect "$host:443" -verify_hostname "$host" -verify_return_error)
  if [ -n "$cabundle" ]; then verify_args+=(-CAfile "$cabundle"); fi
  result=$(echo | openssl s_client "${verify_args[@]}" 2>&1)
  if echo "$result" | grep -q "Verify return code: 0 (ok)" && ! echo "$result" | grep -qiE "verify error|verification error|certificate verify failed"; then
    pass "$host: Certificate chain is trusted and matches the hostname"
  else
    fail "$host: Certificate verification failed. The CA bundle might be missing intermediate certificates, or an issuer might have expired."
    echo "$result" | grep -iE "verify error|verification error|certificate verify failed"
  fi
  cert=$(echo | openssl s_client -servername "$host" -connect "$host:443" 2>/dev/null | openssl x509 2>/dev/null)
  if [ -z "$cert" ]; then
    fail "$host: No certificate was presented"
  elif echo "$cert" | openssl x509 -noout -checkend $((warn_days * 86400)) >/dev/null; then
    pass "$host: Certificate does not expire within $warn_days days"
  else
    fail "$host: Certificate expires within $warn_days days"
  fi
  echo "$cert" | openssl x509 -noout -subject -issuer -dates 2>/dev/null
}

for h in "${hosts[@]}"; do
  check_tls "$h"
done

echo
if [ "$failures" -gt 0 ]; then
  echo "$failures check(s) failed."
  exit 1
fi
echo "All checks passed."
