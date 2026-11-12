#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

name_pattern='^[a-z0-9]+(-[a-z0-9]+)*$'
agent_pattern='^([a-z0-9]+(-[a-z0-9]+)*)-(fable|opus|sonnet|haiku)-(low|medium|high|xhigh|max)$'
marketplace=.claude-plugin/marketplace.json
status=0

fail() {
  echo "$1: $2"
  status=1
}

frontmatter_value() {
  local value
  value=$(sed -n "s/^$2: *//p" <<< "$1")
  value=${value#[\"\']}
  value=${value%[\"\']}
  echo "$value"
}

agent_shared_part() {
  awk '
    NR == 1 && $0 == "---" { in_frontmatter = 1; print; next }
    in_frontmatter && $0 == "---" { in_frontmatter = 0; print; next }
    in_frontmatter && /^(name|description|model|effort):/ { next }
    { print }
  ' "$1"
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

  agents=
  for file in "$plugin"/agents/*.md; do
    base=$(basename "$file" .md)
    frontmatter=$(awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } { print }' "$file")
    if [ -z "$frontmatter" ]; then
      fail "$file" "must start with frontmatter between two --- lines"
      continue
    fi
    name=$(frontmatter_value "$frontmatter" name)
    model=$(frontmatter_value "$frontmatter" model)
    effort=$(frontmatter_value "$frontmatter" effort)

    if [ "$name" != "$base" ]; then
      fail "$file" "name must be $base"
    fi
    if [[ ! $name =~ $agent_pattern ]]; then
      fail "$file" "name must be <role>-<fable|opus|sonnet|haiku>-<low|medium|high|xhigh|max> with a kebab-case role, not $name"
      continue
    fi
    role=${BASH_REMATCH[1]}
    name_model=${BASH_REMATCH[3]}
    name_effort=${BASH_REMATCH[4]}
    if [ "$model" != "$name_model" ]; then
      fail "$file" "model must be $name_model, the model in its name, not $model"
    fi
    if [ "$effort" != "$name_effort" ]; then
      fail "$file" "effort must be $name_effort, the effort in its name, not $effort"
    fi

    first=
    while read -r seen_role seen_file; do
      if [ "$seen_role" = "$role" ]; then
        first=$seen_file
        break
      fi
    done <<< "$agents"
    if [ -z "$first" ]; then
      agents+="$role $file"$'\n'
    elif [ "$(agent_shared_part "$file")" != "$(agent_shared_part "$first")" ]; then
      fail "$file" "must match $first except for its name, description, model, and effort, because both have the role $role"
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
