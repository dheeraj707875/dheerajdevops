#!/usr/bin/env bash
# Git workflow automation script for company-devops-platform.
set -euo pipefail

# Initialize Git repo and configure metadata
git init
git config user.name "DevOps Automation"
git config user.email "devops@example.com"

echo "# company-devops-platform" > README.md
mkdir -p .github/workflows
mkdir -p scripts

git add .
git commit -m "Linux setup: initialize project structure and baseline configs"

git branch -m main

git checkout -b development

git checkout -b staging

git checkout -b production

git checkout development

echo "Git workflow initialized"

# Simulate a conflict
git checkout staging
printf "line-a\nline-b\n" > conflict-file.txt
git add conflict-file.txt
git commit -m "Add conflict-file on staging"

git checkout development
printf "line-a\nline-c\n" > conflict-file.txt
git add conflict-file.txt
git commit -m "Add conflicting content on development"

git merge staging || {
  echo "Merge conflict detected. Resolving..."
  git checkout --ours conflict-file.txt
  sed -i 's/line-b/line-b/' conflict-file.txt
  git add conflict-file.txt
  git commit -m "Resolve merge conflict for conflict-file"
}

git stash push -m "WIP changes before cherry-pick"

git checkout staging
printf "featureA=true\n" >> conflict-file.txt
git add conflict-file.txt
git commit -m "Add featureA flag on staging"

# Cherry-pick into development
git checkout development
git cherry-pick staging~0 || true

# Rebase development onto staging
git checkout development
git rebase staging || true

# Create a revert example
git revert --no-commit HEAD || true

git reset --hard HEAD~1 || true

git stash pop || true

echo "Git workflow operations complete."