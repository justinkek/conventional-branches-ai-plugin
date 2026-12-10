#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
BUILT="${CONVENTIONAL_BRANCHES_AI_PLUGIN_BUILT:-$REPOSITORY/distributions}"
GUARD="$BUILT/claude/hooks/guard-branch-names.sh"

pass=0
fail=0

verdict() {
  jq --null-input --arg command "$1" \
    '{tool_name:"Bash",tool_input:{command:$command}}' | bash "$GUARD"
}

assert_refuses() {
  local label="$1" command="$2"
  if verdict "$command" | grep --quiet --fixed-strings '"deny"'; then
    printf "  OK  %s\n" "$label"
    pass=$((pass + 1))
  else
    printf "  KO  %s — the guard let it through\n" "$label"
    fail=$((fail + 1))
  fi
}

assert_allows() {
  local label="$1" command="$2"
  if verdict "$command" | grep --quiet --fixed-strings '"deny"'; then
    printf "  KO  %s — the guard refused it\n" "$label"
    fail=$((fail + 1))
  else
    printf "  OK  %s\n" "$label"
    pass=$((pass + 1))
  fi
}

printf "Test group: a name in the convention passes\n"

assert_allows "a feature" "git checkout -b feature/add-login-page"
assert_allows "the short form of a defect" "git switch -c fix/header-bug"
assert_allows "a release carrying dots" "git checkout -b release/v1.2.0"
assert_allows "a ticket number in the description" "git checkout -b feature/proj-123-new-login"
assert_allows "a trunk branch" "git checkout -b main"
assert_allows "a remote branch a push would create" \
  "git push -u origin HEAD:refs/heads/chore/update-dependencies"

printf "\nTest group: a command that creates no branch is left alone\n"

assert_allows "moving to a branch that exists" "git checkout some-old-branch"
assert_allows "deleting one" "git branch -d Some_Old_Branch"
assert_allows "listing them" "git branch --list"
assert_allows "setting an upstream" "git branch --set-upstream-to=origin/Whatever"
assert_allows "a push of a branch already made" "git push -u origin HEAD"

printf "\nTest group: the type\n"

assert_refuses "a name carrying no type" "git checkout -b add-login-page"
assert_refuses "a type outside the list" "git checkout -b wip/add-login-page"
assert_refuses "a prefix naming the agent" "git checkout -b claude/new-session-tsbzhk"
assert_refuses "a type with no description" "git checkout -b feature/"

printf "\nTest group: the description\n"

assert_refuses "an uppercase letter" "git switch -c feature/AddLogin"
assert_refuses "an underscore" "git checkout -b feature/add_login"
assert_refuses "a space" "git checkout -B 'feature/add login'"
assert_refuses "a doubled hyphen" "git checkout -b feature/new--login"
assert_refuses "a trailing dot" "git checkout -b release/v1.2.0."
assert_refuses "a leading hyphen" "git switch -c feature/-new-login"
assert_refuses "a bad name a push would create" \
  "git push origin HEAD:refs/heads/WIP_thing"

printf "\nTest group: a project can allow more\n"

if CONVENTIONAL_BRANCHES_AI_PLUGIN_AGENT_PREFIXES=on verdict "git checkout -b claude/new-session" |
  grep --quiet --fixed-strings '"deny"'; then
  printf "  KO  the agent prefixes switch lets one through — it was still refused\n"
  fail=$((fail + 1))
else
  printf "  OK  the agent prefixes switch lets one through\n"
  pass=$((pass + 1))
fi

if CONVENTIONAL_BRANCHES_AI_PLUGIN_EXTRA_TYPES=spike verdict "git checkout -b spike/try-a-queue" |
  grep --quiet --fixed-strings '"deny"'; then
  printf "  KO  a type the project added is allowed — it was still refused\n"
  fail=$((fail + 1))
else
  printf "  OK  a type the project added is allowed\n"
  pass=$((pass + 1))
fi

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
