#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_DIR="${KERNEL_DIR:-$ROOT/kernel}"
PATCH_ROOT="$ROOT/patches"

if [[ ! -d "$KERNEL_DIR/.git" ]]; then
  echo "ERROR: kernel/ must be a Git checkout before applying patches." >&2
  exit 1
fi

for group in android oppo sm6225 kernelsu; do
  dir="$PATCH_ROOT/$group"
  [[ -d "$dir" ]] || continue
  while IFS= read -r -d '' patch; do
    echo "Applying [$group] $(basename "$patch")"
    git -C "$KERNEL_DIR" am --3way "$patch"
  done < <(find "$dir" -maxdepth 1 -type f \( -name '*.patch' -o -name '*.mbox' \) -print0 | sort -z)
done

echo "Patch series applied successfully."
