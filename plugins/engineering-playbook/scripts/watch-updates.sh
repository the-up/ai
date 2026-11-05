#!/usr/bin/env bash
set -uo pipefail

usage() {
  cat >&2 <<'EOF'
usage: watch-updates.sh <state-dir> <interval-seconds> <tool> [arguments]
  github [participating]
  gitlab
  jira <site> <email> <token-reference> [jql]
  linear <token-reference>
  clickup <token-reference> <team-id>
A token reference is a 1Password secret reference such as op://Vault/Item/credential.
EOF
  exit 2
}

[ $# -ge 3 ] || usage
state_dir=$1
interval=$2
tool=$3
shift 3

mkdir -p "$state_dir"
lock="$state_dir/$tool.pid"
if [ -f "$lock" ] && kill -0 "$(cat "$lock")" 2>/dev/null; then
  echo "$tool: another session already watches this tool (process $(cat "$lock")), so this watch stops"
  exit 0
fi
echo $$ > "$lock"
trap 'rm -f "$lock"' EXIT
trap 'exit 0' TERM INT HUP

seen="$state_dir/$tool.seen"
failures=0
started=0

read_secret() {
  token=$(op read "$1" 2>/dev/null) && [ -n "$token" ] || {
    echo "$tool: could not read $1 from 1Password, so this watch stops"
    exit 1
  }
}

poll_github() {
  gh api "notifications?per_page=50$github_filter" \
    --jq '.[] | "\(.id)@\(.updated_at)\t\(.repository.full_name)#\((.subject.url // "") | split("/") | last)"'
}

poll_gitlab() {
  glab api 'todos?state=pending&per_page=100' \
    | jq -r '.[] | "\(.id)\t\(.target.references.full // .target_url // .id)"'
}

poll_jira() {
  curl -fsS --max-time 30 -u "$jira_email:$token" -G "https://$jira_site/rest/api/3/search/jql" \
    --data-urlencode "jql=$jira_jql" --data-urlencode 'fields=updated' --data-urlencode 'maxResults=100' \
    | jq -r '.issues[] | "\(.key)@\(.fields.updated)\t\(.key)"'
}

poll_linear() {
  curl -fsS --max-time 30 https://api.linear.app/graphql -H "Authorization: $token" -H 'Content-Type: application/json' \
    -d '{"query":"{ notifications(first: 100) { nodes { id updatedAt readAt ... on IssueNotification { issue { identifier } } } } }"}' \
    | jq -r '.data.notifications.nodes[] | select(.readAt == null) | "\(.id)@\(.updatedAt)\t\(.issue.identifier // .id)"'
}

poll_clickup() {
  local since
  since=$(( ($(date +%s) - 86400) * 1000 ))
  curl -fsS --max-time 30 -G "https://api.clickup.com/api/v2/team/$clickup_team/task" -H "Authorization: $token" \
    --data-urlencode "date_updated_gt=$since" --data-urlencode "assignees[]=$clickup_user" \
    --data-urlencode 'subtasks=true' --data-urlencode 'include_closed=true' \
    | jq -r '.tasks[] | "\(.id)@\(.date_updated)\t\(.custom_id // .id)"'
}

case $tool in
  github)
    command -v gh >/dev/null || { echo "github: the gh CLI is missing, so this watch stops"; exit 1; }
    github_filter=
    [ "${1:-}" = participating ] && github_filter='&participating=true'
    ;;
  gitlab)
    command -v glab >/dev/null || { echo "gitlab: the glab CLI is missing, so this watch stops"; exit 1; }
    ;;
  jira)
    [ $# -ge 3 ] || usage
    jira_site=${1#https://}
    jira_site=${jira_site%%/*}
    jira_email=$2
    read_secret "$3"
    jira_jql=${4:-'(assignee = currentUser() OR reporter = currentUser() OR watcher = currentUser()) AND updated >= -1d ORDER BY updated DESC'}
    ;;
  linear)
    [ $# -ge 1 ] || usage
    read_secret "$1"
    ;;
  clickup)
    [ $# -ge 2 ] || usage
    read_secret "$1"
    clickup_team=$2
    clickup_user=$(curl -fsS --max-time 30 https://api.clickup.com/api/v2/user -H "Authorization: $token" | jq -r '.user.id') || {
      echo "clickup: the token was refused, so this watch stops"
      exit 1
    }
    ;;
  *)
    usage
    ;;
esac

while true; do
  if current=$("poll_$tool" 2>"$state_dir/$tool.err"); then
    failures=0
    current=$(printf '%s\n' "$current" | sed '/^$/d' | sort -u)
    if [ $started -eq 0 ]; then
      echo "$tool: watching, $(printf '%s' "$current" | grep -c . ) open updates right now"
      started=1
    else
      new=$(comm -13 "$seen" <(printf '%s\n' "$current") | sed '/^$/d')
      if [ -n "$new" ]; then
        count=$(printf '%s\n' "$new" | wc -l | tr -d ' ')
        refs=$(printf '%s\n' "$new" | cut -f2 | sort -u | head -5 | paste -sd ',' - | sed 's/,/, /g')
        echo "$tool: $count new updates: $refs"
      fi
    fi
    printf '%s\n' "$current" > "$seen"
  else
    failures=$((failures + 1))
    if [ $failures -eq 3 ]; then
      echo "$tool: the last 3 checks failed: $(tail -n 1 "$state_dir/$tool.err" | cut -c1-160)"
    fi
  fi
  sleep "$interval" & wait $!
done
