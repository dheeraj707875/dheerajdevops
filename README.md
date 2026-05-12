# company-devops-platform

[![Development CI](https://github.com/company/devops-cicd-security-platform/actions/workflows/dev-ci.yml/badge.svg)](https://github.com/company/devops-cicd-security-platform/actions/workflows/dev-ci.yml)

## Overview

This repository implements a complete end-to-end DevOps CI/CD security and version control management system using:
- Ubuntu Linux administration
- Git + GitHub branching workflow
- GitHub Actions CI/CD
- SonarQube security and quality scanning
- Open Policy Agent (OPA) policy enforcement

## Repository Structure

- `configs/` - platform configuration files
- `deployments/` - Kubernetes deployment manifests for development and production
- `policies/` - OPA Rego security policy definitions
- `reports/` - generated reports and scan artifacts
- `artifacts/` - pipeline output artifacts
- `backup/` - timestamped configuration backups
- `.github/workflows/` - GitHub Actions pipeline definitions
- `scripts/` - Linux administration, Git workflow, OPA validation, and SonarQube setup scripts
- `sonar-project.properties` - SonarQube scanner configuration

## Branching Strategy

- `main` - stable baseline and documentation
- `development` - active feature integration and CI validation
- `staging` - pre-production acceptance testing
- `production` - production-ready releases

### Workflow

1. Feature work in `development`
2. Create pull request into `staging`
3. Run GitHub Actions CI and SonarQube analysis
4. Promote to `production` after policy validation and testing

## Linux Administration & User Management

### Key Commands

```bash
sudo groupadd developers
sudo groupadd operations
sudo useradd -m -s /bin/bash developer
sudo useradd -m -s /bin/bash tester
sudo useradd -m -s /bin/bash devopsadmin
sudo usermod -aG developers developer
sudo usermod -aG developers tester
sudo usermod -aG operations devopsadmin
sudo chown -R developer:developers /path/to/company-devops-platform
sudo chmod -R 770 /path/to/company-devops-platform
sudo bash -c 'echo "devopsadmin ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/company-devops-platform'
sudo chmod 440 /etc/sudoers.d/company-devops-platform

# Backup config files with timestamp
timestamp=$(date -u +%Y%m%dT%H%M%SZ)
cp configs/deployment.yaml backup/deployment.yaml.${timestamp}
cp configs/pipeline.yaml backup/pipeline.yaml.${timestamp}
cp configs/security.conf backup/security.conf.${timestamp}

# Create a background process and terminate it
sleep 600 &
bg_pid=$!
ps -o pid,ppid,cmd --forest | head -n 20
kill ${bg_pid}

# Create compressed archive
tar -czf backup/company-devops-platform-archive-${timestamp}.tar.gz configs deployments policies reports artifacts

# Display project structure using the helper script
bash scripts/project_tree.sh
```

## Git & GitHub Workflow

### Initialize repository

```bash
git init
git config user.name "DevOps Automation"
git config user.email "devops@example.com"
git checkout -b main
git add .
git commit -m "Linux setup: initialize project structure and baseline configs"
git checkout -b development
git checkout -b staging
git checkout -b production
```

### Commit history examples

- `Linux setup`
- `Git workflow`
- `CI/CD configuration`
- `SonarQube integration`
- `OPA policies`

### Demonstrated Git operations

```bash
git checkout staging
# create a conflict file on staging
printf "line-a\nline-b\n" > conflict-file.txt
git add conflict-file.txt
git commit -m "Add conflict-file on staging"

git checkout development
printf "line-a\nline-c\n" > conflict-file.txt
git add conflict-file.txt
git commit -m "Add conflicting content on development"

git merge staging
# If conflict appears:
# resolve conflict-file.txt manually, then
git add conflict-file.txt
git commit -m "Resolve merge conflict for conflict-file"

git stash push -m "WIP changes before cherry-pick"

git cherry-pick <commit-hash>
git rebase staging
git revert <commit-hash>
git reset --hard <commit-hash>
git stash pop
```

### Git recovery

```bash
git reflog
git checkout HEAD@{1} -- configs/pipeline.yaml
```

### Graphical Git log

```bash
git log --graph --oneline --decorate --all
```

## GitHub Actions CI/CD Pipeline

### `dev-ci.yml`

- Triggers on pushes to the `development` branch
- Builds sample artifacts
- Runs static tests
- Executes SonarQube scan with quality gate enforcement
- Runs OPA validation against deployment manifests
- Stores artifacts in `artifacts/`
- Generates reports in `reports/`

### `prod-deploy.yml`

- Triggers on manual workflow dispatch and pushes to `production`
- Validates production deployment manifests
- Generates rollback report on failure

### Required GitHub Secrets

- `SONAR_HOST_URL`
- `SONAR_TOKEN`

## SonarQube Integration

### Local setup

```bash
bash scripts/sonar_setup.sh
sonar-scanner
```

### SonarQube properties

- `sonar.projectKey=company-devops-platform`
- `sonar.sources=.`
- `sonar.qualitygate.wait=true`
- `sonar.qualitygate.timeout=300`

### Saved report location

- `reports/sonarqube/`

## Open Policy Agent (OPA)

### Policies

- `policies/deployment.rego` - required labels and deployment metadata enforcement
- `policies/security.rego` - non-root and privilege escalation restrictions
- `policies/container.rego` - image tagging and privileged container prevention

### Validation commands

```bash
bash scripts/opa_validate.sh
```

### Failure behavior

Pipeline fails if policies evaluate to deny conditions.

## Deployment Manifests

- `deployments/app-deployment.yaml` - development workload
- `deployments/production-deployment.yaml` - production workload

## SonarQube Sample Reports

Reports are stored under `reports/sonarqube/`.

## Notes

This project is designed to be production-ready with documented steps, GitHub Actions pipelines, security gating, and policy enforcement. Customize secret values and deployment cluster endpoints before connecting to a real GitHub repository and Kubernetes environment.
