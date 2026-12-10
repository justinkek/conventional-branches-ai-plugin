# Branch names

A branch other than `main`, `master` or `develop` is named `<type>/<description>`.

| Type | For |
| --- | --- |
| `feature/`, `feat/` | new work |
| `bugfix/`, `fix/` | a defect |
| `hotfix/` | an urgent fix |
| `release/` | preparing a release |
| `chore/` | everything else, such as dependencies and documentation |

The description says what the work is for, never what made the branch. Write
it in lowercase letters, digits, hyphens and dots, with no hyphen or dot
doubled, leading or trailing. Where there is a ticket number, open the
description with it in lowercase: `feature/proj-123-new-login`.

This is Conventional Branch 1.1.0 without the prefixes that name the agent
that made the branch - `ai/`, `claude/`, `codex/`, `copilot/` and `cursor/`.
They say how the work was done rather than what it is for, and a name carries
one prefix, so taking one of them costs the branch its purpose. {agent-prefixes=off}

This is Conventional Branch 1.1.0, so the prefixes that name the agent -
`ai/`, `claude/`, `codex/`, `copilot/` and `cursor/` - are allowed too. {agent-prefixes=on}
