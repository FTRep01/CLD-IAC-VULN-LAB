#!/usr/bin/env bash
# Executa tfsec contra os dois stacks.
set -euo pipefail

command -v tfsec >/dev/null 2>&1 || { echo "Instale: https://aquasecurity.github.io/tfsec/latest/guides/installation/"; exit 1; }

mkdir -p scans/sample-reports

echo ">> tfsec :: stack vulnerável"
tfsec environments/vulnerable-stack --format json > scans/sample-reports/tfsec-vulnerable-report.json || true

echo ">> tfsec :: stack seguro"
tfsec environments/secure-stack --format json > scans/sample-reports/tfsec-secure-report.json || true

echo "Relatórios salvos em scans/sample-reports/"
