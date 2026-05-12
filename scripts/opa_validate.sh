#!/usr/bin/env bash
# Validate Kubernetes deployment manifests against OPA Rego policies.
set -euo pipefail

# Install OPA if missing
if ! command -v opa >/dev/null 2>&1; then
  curl -L -o /tmp/opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64
  chmod +x /tmp/opa
  sudo mv /tmp/opa /usr/local/bin/opa
fi

mkdir -p reports

# Run policy checks for each deployment manifest
for manifest in deployments/*.yaml; do
  echo "Validating ${manifest}" | tee -a reports/opa-validation-report.txt
  opa eval --data policies --input "${manifest}" 'data.deployment.deny or data.security.deny or data.container.deny' --format pretty >> reports/opa-validation-report.txt
  echo "---" >> reports/opa-validation-report.txt
done

echo "OPA validation complete."