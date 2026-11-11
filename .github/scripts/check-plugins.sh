#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

name_pattern='^[a-z0-9]+(-[a-z0-9]+)*$'
marketplace=.claude-plugin/marketplace.json
status=0

fail() {
  echo "$1: $2"
  status=1
}

for plugin in plugins/*/; do
  plugin=${plugin%/}
  plugin_name=${plugin#plugins/}
  manifest="$plugin/.claude-plugin/plugin.json"
  index="$plugin/AGENTS.md"

  if [ ! -f "$manifest" ]; then
    fail "$plugin" "must have .claude-plugin/plugin.json"
  elif [ "$(jq -r '.name' "$manifest")" != "$plugin_name" ]; then
    fail "$manifest" "name must be $plugin_name"
  fi
  if ! jq -e --arg name "$plugin_name" --arg source "./$plugin" \
    'any(.plugins[]; .name == $name and .source == $source)' "$marketplace" > /dev/null; then
    fail "$marketplace" "must list $plugin_name with the source ./$plugin"
  fi

  for file in "$plugin"/skills/*/SKILL.md; do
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
    if [ -f "$index" ] && ! grep -qF "](${file#"$plugin"/})" "$index"; then
      fail "$index" "must link ${file#"$plugin"/}"
    fi
  done

  for file in "$plugin"/agents/*.md; do
    frontmatter=$(awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } { print }' "$file")
    model=$(sed -n 's/^model: *//p' <<< "$frontmatter")
    model=${model#\"}
    model=${model%\"}
    case $model in
      '' | fable | opus | sonnet | haiku | inherit) ;;
      *) fail "$file" "model must be an alias (fable, opus, sonnet, haiku) or inherit, not $model" ;;
    esac
    if grep -q '^autoCompactWindow:' <<< "$frontmatter"; then
      window=$(sed -n 's/^autoCompactWindow:[[:space:]]*//p' <<< "$frontmatter" | sed 's/[[:space:]]*$//')
      if [[ ! $window =~ ^[1-9][0-9]{5,6}$ ]] || [ "$window" -gt 1000000 ]; then
        fail "$file" "autoCompactWindow must be a whole number of tokens from 100000 to 1000000, not '$window'"
      fi
    fi
  done

  if [ -f "$index" ] && [ "$(wc -m < "$index")" -gt 10000 ]; then
    fail "$index" "must be at most 10000 characters, the limit for hook output"
  fi
done

sources=$(jq -r '.plugins[].source | strings' "$marketplace")
while IFS= read -r source; do
  if [ -n "$source" ] && [ ! -d "$source" ]; then
    fail "$marketplace" "source $source does not exist"
  fi
done <<< "$sources"

for file in *.md plugins/*/*.md plugins/*/skills/*/SKILL.md; do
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
