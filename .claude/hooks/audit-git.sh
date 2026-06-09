#!/usr/bin/env bash
# PreToolUse(Bash) hook: append every git/gh command Claude runs to a DAILY
# audit log under .claude/logs/, and prune logs older than 7 days.
# Pure logging — it NEVER blocks (always exits 0). Because hooks fire on every
# matching tool call regardless of permission mode, this audit trail keeps
# working even in the bypassPermissions container (where prompts are off).
#
# Reads the standard hook payload from stdin; needs `jq` (present in the image).
set -euo pipefail

command="$(jq -r '.tool_input.command // empty')"
[ -z "$command" ] && exit 0

# Only audit git / gh invocations (incl. after &&, ;, | or a leading `sudo`).
printf '%s' "$command" | grep -qE '(^|[;&|][[:space:]]*)(sudo[[:space:]]+)?(git|gh)([[:space:]]|$)' || exit 0

logdir="${CLAUDE_PROJECT_DIR:-.}/.claude/logs"
mkdir -p "$logdir"
logfile="$logdir/git-$(date -u +%Y-%m-%d).log"   # one file per day = rotation

# On the first entry of a new day, prune audit logs older than 7 days.
# Gated on "today's file doesn't exist yet" so the find runs ~once/day, not per command.
if [ ! -f "$logfile" ]; then
  find "$logdir" -name 'git-*.log' -type f -mtime +7 -delete 2>/dev/null || true
fi

printf '%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$command" >> "$logfile"
exit 0
