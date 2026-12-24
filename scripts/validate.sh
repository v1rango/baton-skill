#!/bin/sh
# Validate a Baton HANDOFF.md file.
# Usage: sh scripts/validate.sh [path/to/HANDOFF.md]

set -u

file="${1:-HANDOFF.md}"
status=0

if [ ! -f "$file" ]; then
  echo "FAIL: file not found: $file" >&2
  exit 1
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
while IFS= read -r section; do
  [ -z "$section" ] && continue
  if ! grep -qE "^##[[:space:]]+${section}[[:space:]]*$" "$file"; then
    echo "MISSING section: ## $section"
    missing=1
    status=1
  fi
done <<EOF
$required_sections
EOF

if [ "$missing" -eq 0 ]; then
  echo "OK: all required sections present"
fi

lines=$(wc -l < "$file" | tr -d ' ')
if [ "$lines" -gt 150 ]; then
  echo "WARN: $lines lines — keep handoffs at 120 lines or fewer"
fi

if grep -nE '(sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----)' "$file" >/dev/null 2>&1; then
  echo "FAIL: possible secret detected — redact it before sharing or committing"
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo "PASS: $file"
else
  echo "FAIL: $file"
fi
exit "$status"
