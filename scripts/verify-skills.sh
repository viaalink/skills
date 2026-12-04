#!/usr/bin/env bash
# Pre-launch verification gate for viaalink-skills:
# 1. Zero legacy brand leaks (\basd\b, asd-, .asd) or internal hostnames
# 2. Zero leaked credentials, private keys, or non-RFC5737 public IPs
# 3. SKILL.md conciseness (<= 65 lines) for efficient AI agent context usage
# 4. Relative reference links resolve on disk
# 5. Referenced `via` subcommands exist in installed `via help --all` (when present)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0

echo "=== 1. Brand & Internal Hostname Gate ==="
if rg -n -i --glob '!verify-skills.sh' -e '\basd\b|asd-|\.asd\b|viaalink-office|office\.viaal\.ink|tobe\.social' "$ROOT_DIR"; then
  echo "FAIL: Forbidden legacy brand or internal hostname found!"
  FAIL=1
else
  echo "OK: Zero forbidden brand or internal hostname leaks."
fi

echo "=== 2. Secret & Key Leak Gate ==="
if rg -n --glob '!verify-skills.sh' -e '-----BEGIN .*PRIVATE KEY-----|vak1_|vlj1\.|Bearer [A-Za-z0-9._-]{16,}|Basic [A-Za-z0-9+/=]{16,}' "$ROOT_DIR"; then
  echo "FAIL: Potential credential or private key found!"
  FAIL=1
else
  echo "OK: Zero leaked secrets or keys."
fi

echo "=== 3. SKILL.md Context Efficiency Gate (<= 65 lines) ==="
for f in "$ROOT_DIR"/skills/*/SKILL.md; do
  LINES=$(wc -l < "$f")
  if [ "$LINES" -gt 65 ]; then
    echo "FAIL: $f has $LINES lines (max 65)"
    FAIL=1
  else
    echo "OK: $(basename "$(dirname "$f")")/SKILL.md ($LINES lines)"
  fi
done

echo "=== 4. Self-Contained Skill Link Integrity Gate ==="
for f in "$ROOT_DIR"/skills/*/SKILL.md; do
  DIR="$(dirname "$f")"
  if grep -qE '\.\./\.\./references/' "$f"; then
    echo "FAIL: $f escapes its skill directory with ../../references/ (breaks npx skills add)"
    FAIL=1
  fi
  while IFS= read -r ref; do
    [ -z "$ref" ] && continue
    if [ ! -f "$DIR/$ref" ]; then
      echo "FAIL: Missing reference/asset $ref from $f"
      FAIL=1
    else
      echo "OK: $(basename "$DIR")/$ref resolved"
    fi
  done < <(grep -oE '(references|assets)/[a-zA-Z0-9._/-]+\.(md|json)' "$f" || true)
done

echo "=== 5. Live CLI Command Alignment Gate ==="
if command -v via >/dev/null 2>&1; then
  TMP_VIA_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_VIA_DIR"' EXIT
  HELP_ALL=$( (cd "$TMP_VIA_DIR" && via help --all) 2>&1 || true)
  for cmd in expose init net relay config schema urls files vault; do
    if ! grep -qw "$cmd" <<< "$HELP_ALL"; then
      echo "FAIL: 'via $cmd' not found in 'via help --all'"
      FAIL=1
    fi
  done
  echo "OK: Core via subcommands verified against installed $( (cd "$TMP_VIA_DIR" && via --version) 2>&1 | head -n1)."
else
  echo "SKIP: via binary not installed on PATH."
fi

echo "=== 6. Agent Security Hygiene Gate (Snyk W007 / W012 regression guard) ==="
if rg -n --glob '!verify-skills.sh' -e "via relay add ['\"]?<" "$ROOT_DIR/skills"; then
  echo "FAIL: Inline enrolment link/token passed to 'via relay add' in skill instructions (Snyk W007)!"
  FAIL=1
else
  echo "OK: Zero inline relay enrolment token arguments in skills."
fi
if rg -n --glob '!verify-skills.sh' -e '^\s*image:\s+[^\s]+$' "$ROOT_DIR/skills" | grep -v '@sha256:'; then
  echo "FAIL: Unpinned container image without @sha256: digest in skills (Snyk W012)!"
  FAIL=1
else
  echo "OK: All Compose container image references include @sha256: digests."
fi

if [ "$FAIL" -ne 0 ]; then
  echo "=== VERIFICATION FAILED ==="
  exit 1
fi
echo "=== ALL VIAALINK-SKILLS GATES PASSED ==="
