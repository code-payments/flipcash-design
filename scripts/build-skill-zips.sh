#!/usr/bin/env bash
# Build one uploadable zip per skill, for agents that take a skill as a file (ChatGPT).
# Each zip is <name>/SKILL.md with docs/, tokens/ and agents/ beside it, read from HEAD.
# skills/ is left out: an upload may contain only one SKILL.md.
#
# Usage: scripts/build-skill-zips.sh [output-dir]   (default: dist/)
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$root/dist}
mkdir -p "$out"
out=$(cd "$out" && pwd)

# walkthrough is left out: it needs an app repo to read and build.
skills=(critique design-spec handoff preflight)

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

for name in "${skills[@]}"; do
  mkdir "$stage/$name"
  git -C "$root" archive HEAD docs tokens agents | tar -x -C "$stage/$name"
  git -C "$root" show "HEAD:skills/$name/SKILL.md" > "$stage/$name/SKILL.md"
  rm -f "$out/$name.zip"
  (cd "$stage" && zip -qrX "$out/$name.zip" "$name")
  echo "$out/$name.zip"
done

echo "built from $(git -C "$root" rev-parse --short HEAD)"
