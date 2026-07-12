#!/bin/bash
# scripts/deploy.sh
#
# Phase 2 fix: this used to be a second, independent deployment path that
# duplicated (and drifted from) what helmfile.yaml does -- it applied
# rules/dashboards differently, didn't run the kustomize postRenderer, and
# had its own separate bugs (see Phase 1 notes in git history). Rather than
# maintain two copies of the same logic, this script is now a thin wrapper:
# helmfile.yaml + kustomization.yaml are the single source of truth for
# what gets deployed, and this script just invokes them with sane defaults
# and a couple of preflight checks for local/manual use.
set -euo pipefail

ENVIRONMENT="${1:-}"

if [[ -z "${ENVIRONMENT}" ]]; then
  echo "Usage: $0 <dev|staging|prod>"
  echo "  (no default environment is chosen for you -- prod-sized"
  echo "   resources should never be an accidental side effect of a typo)"
  exit 1
fi

for bin in helmfile kubectl kustomize; do
  if ! command -v "${bin}" >/dev/null 2>&1; then
    echo "Required tool '${bin}' not found on PATH." >&2
    exit 1
  fi
done

echo "Deploying environment: ${ENVIRONMENT}"
helmfile -e "${ENVIRONMENT}" apply

echo ""
echo "Deployment complete!"
echo ""
echo "No public/NodePort endpoints are exposed by default (Grafana ingress"
echo "is configured for host 'grafana.local' -- point DNS/hosts file at your"
echo "ingress controller, or port-forward manually below)."
echo ""
echo "Grafana admin credentials: see the 'grafana-admin' Secret in monitoring"
echo "  kubectl get secret grafana-admin -n monitoring -o jsonpath='{.data.admin-password}' | base64 -d"
echo ""
echo "To port-forward manually:"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80"
echo "  kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090"
