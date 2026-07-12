#!/bin/bash
# scripts/kustomize-post-renderer.sh
#
# Helm postRenderer hook. Helm pipes the fully-rendered chart manifests
# into this script on stdin; whatever we print to stdout is what actually
# gets applied. We pass that stream through as one resource, and add the
# repo's own prometheus-rules/ and grafana-dashboards/ (built via
# `kustomization.yaml`) as additional resources in the same output stream.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 1. Emit Helm's own rendered output untouched.
cat -

# 2. Emit the repo's Kustomize-built extras (PrometheusRule, dashboard
#    ConfigMaps, Alertmanager secret) as additional YAML documents.
echo "---"
kustomize build "${REPO_ROOT}"
