#!/usr/bin/env bash
set -uo pipefail

PASS=0
FAIL=0

check() {
  local id="$1" desc="$2" cmd="$3"
  if eval "$cmd" >/dev/null 2>&1; then
    printf "[PASS] %-6s %s\n" "$id" "$desc"
    PASS=$((PASS + 1))
  else
    printf "[FAIL] %-6s %s\n" "$id" "$desc"
    FAIL=$((FAIL + 1))
  fi
}

echo "=== NT548 Lab 03 - Group 03 Verification ==="

check "Cau 1" "Helm kube-prometheus-stack deployed & pods Running" \
  "helm status kube-prom -n monitoring | grep -q 'STATUS: deployed' && [ \$(kubectl -n monitoring get pods --no-headers | grep -Evc 'Running|Completed') -eq 0 ]"

check "Cau 2" "Cilium Ingress, cert-manager ClusterIssuer & 3 TLS Certs Ready" \
  "kubectl get ingressclass cilium && kubectl get clusterissuer selfsigned-issuer -o jsonpath='{.status.conditions[0].status}' | grep -q True && [ \$(kubectl -n monitoring get certificate --no-headers | grep -c True) -eq 3 ] && kubectl -n monitoring get ingress monitoring-ingress -o jsonpath='{.spec.ingressClassName}' | grep -qx cilium"

check "Cau 3" "ServiceMonitor guestbook-gateway & Service port named http" \
  "kubectl -n guestbook get svc gateway -o jsonpath='{.spec.ports[0].name}' | grep -qx http && kubectl -n monitoring get servicemonitor guestbook-gateway -o jsonpath='{.metadata.labels.release}' | grep -qx kube-prom"

check "Cau 4" "PrometheusRule, AlertmanagerConfig, Secret & no secrets in Git" \
  "kubectl -n monitoring get prometheusrule guestbook-custom-alerts && kubectl -n monitoring get alertmanagerconfig group03-slack-email && kubectl -n monitoring get secret alertmanager-secrets && ! git grep -nE 'hooks\.slack\.com/services/[A-Z0-9]+|smtp-password:' -- ':!*.example.yaml'"

check "Cau 5" "2 Grafana Dashboard ConfigMaps provisioned (grafana_dashboard=1)" \
  "[ \$(kubectl -n monitoring get cm -l grafana_dashboard=1 --no-headers | wc -l) -ge 2 ]"

echo "--------------------------------------------"
echo "Summary: ${PASS} PASSED, ${FAIL} FAILED"
[ "$FAIL" -eq 0 ]