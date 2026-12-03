#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

git submodule sync --recursive
git submodule update --init --remote --recursive

git submodule foreach --recursive '
  branch=$(git config -f "$toplevel/.gitmodules" "submodule.$name.branch" || echo "main")
  git fetch --prune origin "$branch"
  git checkout "$branch"
  git pull --ff-only origin "$branch"
'

git submodule status --recursive
