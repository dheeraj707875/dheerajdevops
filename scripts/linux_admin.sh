#!/usr/bin/env bash
# Linux administration and user/group management script for company-devops-platform.
set -euo pipefail

PROJECT_ROOT="$(pwd)"

# Create local project directories
mkdir -p "${PROJECT_ROOT}/configs" "${PROJECT_ROOT}/deployments" "${PROJECT_ROOT}/policies" "${PROJECT_ROOT}/reports/sonarqube" "${PROJECT_ROOT}/artifacts" "${PROJECT_ROOT}/backup"

# User and group setup (requires sudo privileges)
sudo groupadd -f developers
sudo groupadd -f operations
sudo useradd -m -s /bin/bash developer || true
sudo useradd -m -s /bin/bash tester || true
sudo useradd -m -s /bin/bash devopsadmin || true
sudo usermod -aG developers developer
sudo usermod -aG developers tester
sudo usermod -aG operations devopsadmin

# Grant developers read/write permissions on project directories
sudo chown -R developer:developers "${PROJECT_ROOT}"
sudo chmod -R 770 "${PROJECT_ROOT}"

# Make devopsadmin a sudoer with NOPASSWD for administration tasks
if ! sudo grep -q '^devopsadmin' /etc/sudoers.d/company-devops-platform 2>/dev/null; then
  echo 'devopsadmin ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/company-devops-platform
  sudo chmod 440 /etc/sudoers.d/company-devops-platform
fi

# Create config files
cat > "${PROJECT_ROOT}/configs/deployment.yaml" <<'EOF'
# Deployment configuration manifest for the CI/CD pipeline
apiVersion: apps/v1
kind: Deployment
metadata:
  name: company-devops-platform
  labels:
    app: company-devops-platform
spec:
  replicas: 2
EOF

cat > "${PROJECT_ROOT}/configs/pipeline.yaml" <<'EOF'
pipeline:
  trigger:
    branches: [development]
  stages: [checkout, build, test, security-validation, deploy]
EOF

cat > "${PROJECT_ROOT}/configs/security.conf" <<'EOF'
[security]
enforce_image_tagging=true
enforce_non_root=true
prevent_privileged_containers=true
EOF

# Backup the config files with timestamps
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
cp "${PROJECT_ROOT}/configs/deployment.yaml" "${PROJECT_ROOT}/backup/deployment.yaml.${timestamp}"
cp "${PROJECT_ROOT}/configs/pipeline.yaml" "${PROJECT_ROOT}/backup/pipeline.yaml.${timestamp}"
cp "${PROJECT_ROOT}/configs/security.conf" "${PROJECT_ROOT}/backup/security.conf.${timestamp}"

# Demonstrate a background process and process tree
sleep 600 &
bg_pid=$!
echo "Background process started with PID=${bg_pid}"
ps -o pid,ppid,cmd --forest | head -n 20
kill "${bg_pid}" >/dev/null 2>&1 || true

# Create compressed archive of artifacts and configs
tar -czf "${PROJECT_ROOT}/backup/company-devops-platform-archive-${timestamp}.tar.gz" -C "${PROJECT_ROOT}" configs deployments policies reports artifacts

echo "Linux setup complete. Backup and archive created."