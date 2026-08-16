#!/usr/bin/env bash
# Executa Checkov contra os dois stacks e salva relatórios comparativos.
set -euo pipefail

command -v checkov >/dev/null 2>&1 || { echo "Instale: pip install checkov"; exit 1; }

mkdir -p scans/sample-reports

echo ">> Escaneando stack VULNERÁVEL..."
checkov -d environments/vulnerable-stack \
  --output json \
  --output-file-path scans/sample-reports/checkov-vulnerable-report.json || true

echo ">> Escaneando stack SEGURO..."
checkov -d environments/secure-stack \
  --output json \
  --output-file-path scans/sample-reports/checkov-secure-report.json || true

echo ">> Comparando quantidade de falhas..."
python3 - << 'PYEOF'
import json
for label, path in [("VULNERAVEL", "scans/sample-reports/checkov-vulnerable-report.json"),
                     ("SEGURO", "scans/sample-reports/checkov-secure-report.json")]:
    try:
        with open(path) as f:
            data = json.load(f)
        results = data.get("results", data) if isinstance(data, dict) else data
        failed = results.get("failed_checks", []) if isinstance(results, dict) else []
        print(f"{label}: {len(failed)} checks falharam")
    except FileNotFoundError:
        print(f"{label}: relatório não encontrado (rode o checkov primeiro)")
PYEOF
