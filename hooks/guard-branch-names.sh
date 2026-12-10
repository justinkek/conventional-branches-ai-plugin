#!/usr/bin/env bash

payload="$(cat)"

. "$(dirname "$0")/lib/tool.sh"
. "$(dirname "$0")/lib/permission.sh"

# The names a branch may carry with no prefix at all.
TRUNK='main master develop'

# The prefixes Conventional Branch 1.1.0 gives the work's purpose.
types="feature feat bugfix fix hotfix release chore"

# The prefixes it gives the agent that made the branch. They say how the work
# was done rather than what it is for, so they are off unless a project turns
# them on.
if setting_on AGENT_PREFIXES; then
  types="$types ai claude codex copilot cursor"
fi

extra="$(setting_value EXTRA_TYPES)"
if [ -n "$extra" ]; then
  types="$types $(printf '%s' "$extra" | tr ':' ' ')"
fi

# The branch a git command would create. A command that creates none prints
# nothing, and the guard says nothing about it.
branches_in() {
  printf '%s\n' "$1" | awk '
    function emit(name) { if (name != "" && name !~ /^-/) print name }
    {
      for (i = 1; i <= NF; i++) {
        if ($i != "git") continue
        verb = $(i + 1)
        if (verb == "checkout" || verb == "switch") {
          for (j = i + 2; j <= NF; j++) {
            if ($j == "-b" || $j == "-B" || $j == "-c" || $j == "-C") { emit($(j + 1)); break }
          }
        } else if (verb == "branch") {
          for (j = i + 2; j <= NF; j++) {
            if ($j ~ /^-/) {
              # Every flag that names an existing branch rather than a new one.
              if ($j ~ /^(-d|-D|-m|-M|-c|-C|--delete|--move|--copy|--list|--contains|--merged|--no-merged|--set-upstream-to|--unset-upstream|-u|--show-current|-a|-r|-v|-vv|--all|--remotes)$/) { exit }
              continue
            }
            emit($j); break
          }
        } else if (verb == "push") {
          for (j = i + 2; j <= NF; j++) {
            if ($j ~ /:/) { split($j, parts, ":"); emit(parts[2]); break }
          }
        }
      }
    }'
}

named() {
  # refs/heads/<name> names the same branch as <name>.
  printf '%s' "${1#refs/heads/}"
}

trunk() {
  local name
  for name in $TRUNK; do [ "$1" = "$name" ] && return 0; done
  return 1
}

typed() {
  local type
  for type in $types; do [ "$1" = "$type" ] && return 0; done
  return 1
}

refusals=""
refuse() {
  refusals="${refusals}
  - ${1}
    ${2}"
}

checked() {
  local branch="$1" type description
  trunk "$branch" && return 0

  case "$branch" in
  */*) ;;
  *)
    refuse "$branch" "carries no type, and a branch is named <type>/<description>"
    return 0
    ;;
  esac

  type="${branch%%/*}"
  description="${branch#*/}"

  if ! typed "$type"; then
    refuse "$branch" "opens on '${type}', and the types are: $(printf '%s' "$types" | tr ' ' ',' | sed 's/,/, /g')"
  fi

  case "$description" in
  *[!a-z0-9.-]*)
    refuse "$branch" "holds something outside lowercase letters, digits, hyphens and dots"
    ;;
  esac

  case "$description" in
  -* | .* | *- | *.)
    refuse "$branch" "opens or ends on a hyphen or a dot"
    ;;
  esac

  case "$description" in
  *--* | *..* | *-.* | *.-*)
    refuse "$branch" "doubles a hyphen or a dot"
    ;;
  esac

  [ -n "$description" ] || refuse "$branch" "carries a type and no description"
}

while IFS= read -r entry; do
  [ -n "$entry" ] || continue
  command="$(jq --raw-output '.command // empty' <<< "$entry")"
  [ -n "$command" ] || continue
  while IFS= read -r branch; do
    [ -n "$branch" ] || continue
    checked "$(named "$branch")"
  done <<EOF
$(branches_in "$command")
EOF
done <<EOF
$(tool_entries "$payload")
EOF

[ -n "$refusals" ] || exit 0

hook_permission deny "This branch name breaks a rule $(plugin_folder rules)/conventional-branches.md states:${refusals}

Read that file, name the branch again, and run the command once more."
exit 0
