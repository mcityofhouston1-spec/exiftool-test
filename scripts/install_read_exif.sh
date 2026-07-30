#!/usr/bin/env bash
# install_read_exif.sh — make scripts/read_exif.sh executable and commit the change
# Usage: ./scripts/install_read_exif.sh
# This script is intended to be run locally after cloning the repo.
set -euo pipefail

TARGET="scripts/read_exif.sh"

if [ ! -e "$TARGET" ]; then
  echo "Target not found: $TARGET" >&2
  exit 1
fi

chmod +x "$TARGET"
echo "Made $TARGET executable."

# If inside a git repo, stage and commit the mode change so it is persisted.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git add "$TARGET"
  git commit -m "Make scripts/read_exif.sh executable"
  echo "Committed executable bit change. Push with: git push"
else
  echo "Not a git repository — executable bit changed locally only."
fi
