#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="symlink"
if [ "${1:-}" = "--copy" ]; then
  MODE="copy"
fi

TARGETS=(
  "$HOME/.claude/skills"
  "$HOME/.agents/skills"
  "$HOME/.cursor/skills"
  "$HOME/.config/opencode/skills"
  "$HOME/.vibe/skills"
)

for base in "${TARGETS[@]}"; do
  mkdir -p "$base"
  for skill_dir in "$ROOT_DIR"/skills/*; do
    [ -d "$skill_dir" ] || continue
    name="$(basename "$skill_dir")"
    dst="$base/$name"
    rm -rf "$dst"
    if [ "$MODE" = "copy" ]; then
      cp -a "$skill_dir" "$dst"
    else
      ln -s "$skill_dir" "$dst"
    fi
  done
  echo "Installed Viaalink skills ($MODE) -> $base"
done
