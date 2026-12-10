<h1 align="center">conventional-branches-ai-plugin</h1>

<p align="center">branch names that say what the work is for</p>

## 1. What it is

`rules/conventional-branches.md` states how a branch is named: `<type>/<description>`, from [Conventional Branch 1.1.0](https://conventionalbranch.org/), without the prefixes that name the agent that made the branch.

`hooks/guard-branch-names.sh` denies the git command that would create a branch outside it, naming what is wrong with the name.

## 2. How it works

| File                         | When it runs             | What it does                                           |
| ---------------------------- | ------------------------ | ------------------------------------------------------ |
| `rules/conventional-branches.md` | session start        | states the convention                                  |
| `hooks/guard-branch-names.sh`    | before a git command | denies a branch name outside it                        |

It reads the branch a `git checkout -b`, `git switch -c`, `git branch` or `git push <remote> <local>:<branch>` would create, and checks the type, the description's characters, and its hyphens and dots. A command that creates no branch reaches no rule.

`ai/`, `claude/`, `codex/`, `copilot/` and `cursor/` are in the specification and off here: they say how the work was done rather than what it is for, and a name carries one prefix, so taking one of them costs the branch its purpose. `AGENT_PREFIXES` turns them back on, and `EXTRA_TYPES` adds a project's own.

## 3. Install

<!-- ai-plugin-sdk install -->

Copy/paste into your CLI prompt:

```text
Install the conventional-branches-ai-plugin plugin from https://github.com/justinkek/conventional-branches-ai-plugin, refer to the repo's INSTALL.md for instructions.
```

Or 🔗 [check the installation instructions](INSTALL.md).

See 🔗 [product compatibility](COMPATIBILITY.md) for what installation,
hooks and reloads support on each product and surface.

<!-- ai-plugin-sdk install end -->

## 4. Tests

    tests/run-tests

The plugin's own behaviour is above. The SDK's suite runs against it too:

    ../ai-plugin-sdk/tests/run-tests "$PWD"
