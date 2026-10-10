#!/usr/bin/env bash
set -euo pipefail

name_pattern='^[a-z0-9]+(-[a-z0-9]+)*$'
status=0

fail() {
  echo "$1: $2"
  status=1
}

for file in skills/*/SKILL.md; do
  folder=$(basename "$(dirname "$file")")
  frontmatter=$(awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } { print }' "$file")
  name=$(sed -n 's/^name: *//p' <<< "$frontmatter")
  description=$(sed -n 's/^description: *//p' <<< "$frontmatter")
  description=${description#\"}
  description=${description%\"}

  if [ "$name" != "$folder" ]; then
    fail "$file" "name must be $folder"
  fi
  if [[ ! $name =~ $name_pattern ]] || [ "${#name}" -gt 64 ]; then
    fail "$file" "name must be kebab-case and at most 64 characters"
  fi
  case $name in
    *anthropic* | *claude*) fail "$file" "name must not contain anthropic or claude" ;;
  esac
  case $description in
    '' | '|'* | '>'*) fail "$file" "description must be a single line" ;;
    *'<'* | *'>'*) fail "$file" "description must not contain < or >" ;;
  esac
  if [ "${#description}" -gt 1024 ]; then
    fail "$file" "description must be at most 1024 characters"
  fi
  if ! grep -qF "]($file)" AGENTS.md; then
    fail AGENTS.md "must link $file"
  fi
done

if [ "$(wc -m < AGENTS.md)" -gt 10000 ]; then
  fail AGENTS.md "must be at most 10000 characters, the limit for hook output"
fi

for file in *.md skills/*/SKILL.md; do
  links=$(grep -oE '[]][(][^)]+[)]' "$file" | sed -E 's/^[]][(]([^)#]*).*/\1/' || true)
  while IFS= read -r target; do
    case $target in
      '' | http://* | https://* | mailto:*) continue ;;
    esac
    if [ ! -e "$(dirname "$file")/$target" ]; then
      fail "$file" "link target $target does not exist"
    fi
  done <<< "$links"
done

exit "$status"
