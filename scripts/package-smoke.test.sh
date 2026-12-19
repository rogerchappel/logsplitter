#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

before="$(git status --porcelain --untracked-files=all)"
npm run package:smoke
# Dry-run packing must not alter repository files or leave an archive behind.
after="$(git status --porcelain --untracked-files=all)"
if [[ "$before" != "$after" ]]; then
  printf 'package smoke changed checkout state\nBefore:\n%s\nAfter:\n%s\n' "$before" "$after" >&2
  exit 1
fi
if find . -maxdepth 1 -name '*.tgz' -print -quit | grep -q .; then
  echo 'package smoke left a tarball in the checkout' >&2
  exit 1
fi
