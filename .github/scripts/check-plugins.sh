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

plugins_dir=providers/claude/plugins

for plugin in "$plugins_dir"/*/; do
  plugin=${plugin%/}
  plugin_name=${plugin#"$plugins_dir"/}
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
    stem=$(basename "$file" .md)
    frontmatter=$(awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } { print }' "$file")
    name=$(sed -n 's/^name: *//p' <<< "$frontmatter")
    name=${name#\"}
    name=${name%\"}
    model=$(sed -n 's/^model: *//p' <<< "$frontmatter")
    model=${model#\"}
    model=${model%\"}
    effort=$(sed -n 's/^effort: *//p' <<< "$frontmatter")
    effort=${effort#\"}
    effort=${effort%\"}
    case $model in
      '' | fable | opus | sonnet | haiku | inherit) ;;
      *) fail "$file" "model must be an alias (fable, opus, sonnet, haiku) or inherit, not $model" ;;
    esac
    if [ "$name" != "$stem" ]; then
      fail "$file" "name must be $stem"
    fi
    if [ -z "$model" ] || [ -z "$effort" ]; then
      fail "$file" "must set model and effort, so that its name can end with them"
    elif [[ $name != *"-$model-$effort" ]]; then
      fail "$file" "name must end with -$model-$effort, its model and effort"
    fi
    case $name in
      builder-*) expected=builder-opus-high ;;
      reviewer-*) expected=reviewer-opus-medium ;;
      *) expected=$name ;;
    esac
    if [ "$name" != "$expected" ]; then
      fail "$file" "name must be $expected: a ${name%%-*} runs only on Opus at ${expected##*-} effort"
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

for file in *.md providers/*.md providers/*/*.md "$plugins_dir"/*/*.md "$plugins_dir"/*/skills/*/SKILL.md; do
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

for file in *.md providers/*.md providers/*/*.md "$plugins_dir"/*/*.md "$plugins_dir"/*/skills/*/SKILL.md; do
  blocks=$(awk '
    /^[[:space:]]*```(bash|sh|shell|console|powershell)[[:space:]]*$/ { inside = 1; start = NR; commands = 0; joined = 0; heredoc = 0; next }
    inside && /^[[:space:]]*```[[:space:]]*$/ { if (commands > 1 && !heredoc) print start; inside = 0; next }
    inside && NF { if (!joined) commands++; joined = ($0 ~ /\\$/); if ($0 ~ /<</) heredoc = 1 }
  ' "$file")
  for line in $blocks; do
    fail "$file:$line" "code block must hold one command, so that it copies and runs on its own"
  done
done

exit "$status"
