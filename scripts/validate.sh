#!/bin/sh
# Validate a Baton HANDOFF.md file.
# Usage: sh scripts/validate.sh [path/to/HANDOFF.md]

set -u

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  printf '%s\n' "Usage: sh scripts/validate.sh [path/to/HANDOFF.md]"
  exit 0
fi

if [ "$#" -gt 1 ]; then
  printf '%s\n' "FAIL: expected at most 1 file argument, got $#" >&2
  exit 1
fi

file="${1:-HANDOFF.md}"
status=0

if [ ! -f "$file" ]; then
  printf '%s\n' "FAIL: file not found: $file" >&2
  exit 1
fi

if [ ! -r "$file" ]; then
  printf '%s\n' "FAIL: file not readable: $file" >&2
  exit 1
fi

if ! grep -qE '^#[[:space:]]+.+$' -- "$file"; then
  printf '%s\n' "MISSING H1 header (# Title)" >&2
  status=1
fi

required_sections="Goal
Status
Changed files
Decisions
Verified
Dead ends
Open questions
Next steps
Constraints
Resume prompt"

missing=0
prev_line=0
order_ok=1
while IFS= read -r section; do
  [ -z "$section" ] && continue
  hit=$(grep -nE "^##[[:space:]]+${section}[[:space:]]*$" -- "$file" | head -n 1 | cut -d: -f1)
  if [ -z "$hit" ]; then
    printf '%s\n' "MISSING section: ## $section" >&2
    missing=1
    status=1
  elif [ "$hit" -lt "$prev_line" ]; then
    printf '%s\n' "ORDER warning: ## $section appears before the previous section" >&2
    order_ok=0
  else
    prev_line="$hit"
  fi
done <<EOF
$required_sections
EOF

if [ "$missing" -eq 0 ] && [ "$order_ok" -eq 1 ]; then
  printf '%s\n' "OK: all required sections present and ordered"
fi

lines=$(wc -l < "$file" | tr -d '[:space:]')
if [ "$lines" -gt 120 ]; then
  printf '%s\n' "WARN: $lines lines — keep handoffs at 120 lines or fewer" >&2
fi

secret_re='((^|[^A-Za-z0-9_])sk-[A-Za-z0-9_-]{16,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{22,}|(AKIA|ASIA)[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|xox[baprs]-[0-9A-Za-z-]{10,}|glpat-[A-Za-z0-9_-]{20,}|npm_[A-Za-z0-9]{30,}|hf_[A-Za-z0-9]{20,}|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----)'
if grep -qE "$secret_re" -- "$file"; then
  printf '%s\n' "FAIL: possible secret detected — redact it before sharing or committing" >&2
  status=1
fi

if [ "$status" -eq 0 ]; then
  printf '%s\n' "PASS: $file"
else
  printf '%s\n' "FAIL: $file" >&2
fi
exit "$status"
