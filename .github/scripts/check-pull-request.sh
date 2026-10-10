#!/usr/bin/env bash
set -euo pipefail

header_pattern='^[A-Z].*[^.]$'
branch_pattern='^feature/([A-Z][A-Z0-9]+-[0-9]+-)?[a-z0-9]+(-[a-z0-9]+)*$'
status=0

check_header() {
  case $2 in
    'Merge '* | 'Revert "'*) return 0 ;;
  esac
  if [[ ! $2 =~ $header_pattern ]] || [ "${#2}" -gt 100 ]; then
    echo "$1 must match $header_pattern and be at most 100 characters: $2"
    status=1
  fi
}

check_header 'PR title' "$PR_TITLE"

if [[ ! $HEAD_REF =~ $branch_pattern ]]; then
  echo "Branch name must match $branch_pattern: $HEAD_REF"
  status=1
fi

subjects=$(git log --format=%s "$BASE_SHA..$HEAD_SHA")
while IFS= read -r subject; do
  if [ -n "$subject" ]; then
    check_header 'Commit header' "$subject"
  fi
done <<< "$subjects"

exit "$status"
