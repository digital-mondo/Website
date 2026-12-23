#!/usr/bin/env bash
# Brings back the original home page. The workflow then rebuilds the site and removes this folder.
set -euo pipefail
git apply --check patches/restore.patch
git apply patches/restore.patch
echo "restore applied"
