#!/usr/bin/env bash
set -euo pipefail

required_files=(
  README.md
  CONTRIBUTING.md
  SECURITY.md
  docs/architecture.md
  docs/roadmap.md
  docs/team-contribution.md
  docs/database-review.md
  docs/testing/test-plan.md
  docs/deployment-plan.md
  database/sqlserver/schema-original-v2.sql
  database/sqlserver/schema-hardening.sql
)

for file in "${required_files[@]}"; do
  test -f "$file" || { echo "Missing required file: $file" >&2; exit 1; }
done

if find . -type f \( -name '~$*' -o -name '*.bak' -o -name '*.mdf' -o -name '*.ldf' \) -not -path './.git/*' | grep -q .; then
  echo "Temporary or database artifact detected." >&2
  exit 1
fi

echo "FEDRA repository structure: OK"
