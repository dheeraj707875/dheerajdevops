#!/usr/bin/env bash
# Install and configure SonarQube scanner for local analysis.
set -euo pipefail

if ! command -v sonar-scanner >/dev/null 2>&1; then
  curl -sSLo /tmp/sonar-scanner.zip https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-4.8.0.2856-linux.zip
  unzip -q /tmp/sonar-scanner.zip -d /tmp
  sudo mv /tmp/sonar-scanner-4.8.0.2856-linux /opt/sonar-scanner
  sudo ln -sf /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner
fi

echo "sonar.projectKey=company-devops-platform" > sonar-project.properties
cat <<'EOF' >> sonar-project.properties
sonar.projectName=company-devops-platform
sonar.sources=.
sonar.host.url=${SONAR_HOST_URL:-http://localhost:9000}
sonar.login=${SONAR_TOKEN:-local-token}
sonar.qualitygate.wait=true
sonar.qualitygate.timeout=300
EOF

echo "SonarQube scanner configured. Run 'sonar-scanner' to scan the repository."