#!/usr/bin/env bash
# Display project structure in tree format.
set -euo pipefail

if ! command -v tree >/dev/null 2>&1; then
  echo "Install tree: sudo apt-get update && sudo apt-get install -y tree"
  exit 1
fi

tree -a -I '.git|node_modules|__pycache__' .
