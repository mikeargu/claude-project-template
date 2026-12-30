# User guide: set up a project with an AI assistant

The assistant reads your repo, asks what it can't find out, runs the installer and
fills in the files. You answer its questions and review the result.

## Before you start

1. **Commit or stash your work**, so its changes are easy to review.
2. **Accept the trust prompt** by opening `claude` in the repo once. Until then the
   project's `allow` rules don't apply.
3. **Have rough answers** to these; "I don't know yet" is fine:
   - What the project is and who it's for.
   - Which commands prove a change is good (lint, types, tests).
   - What looks wrong in the code but is on purpose, and what you keep correcting.
   - What must never happen.
   - Whether you use an Obsidian vault, and whether Codex also works in the repo.
4. **Don't paste secret values.** The assistant only needs variable names.

## The prompt

The short way is `/nuevo-proyecto`, after running `new-project.sh --skill` once. It
answers in your language. Without it, open your assistant in the project folder and paste this, with the `<…>` filled in:

```text
Set up the Claude Code configuration for this project with my template.

Template: <ABSOLUTE PATH TO claude-project-template>
Repo:     <ABSOLUTE PATH TO THIS REPO>
Language for the files: <Spanish / English>

Read AI_SETUP_INSTRUCTIONS.md in the template and follow it. Inspect the repo first
and ask me only what you can't find there. Show me the installer's dry run before
writing. Finish when check-config.sh reports 0 errors and verify.sh runs my real
checks, and tell me what is still open. Don't commit.
```

Add the lines that apply:

```text
- Create the Obsidian memory (--vault). My vault projects live in: <PATH>
- Codex also works in this repo (--codex).
- Install the evals (--evals).
- This repo already has a CLAUDE.md or an older version of this template: migrate it.
- This document describes the project: <PATH>
```

## Review what it wrote

```bash
git diff
.claude/scripts/check-config.sh
./scripts/verify.sh
```

Read `CLAUDE.md` once. For each line ask whether Claude would get it wrong without
it; if not, delete it.

Then open a **new** Claude session and ask: *"What do you know about this project,
and how do you know a change is done?"* It should answer without reading files.

Commit `CLAUDE.md`, `REVIEW.md`, `.worktreeinclude`, `.gitignore`, `.claude/`,
`scripts/verify.sh`, and `AGENTS.md` or `evals/` if you installed them.

## Day to day

| When | Do |
|---|---|
| The work is unclear or won't fit in one session | `/spec <idea>`, then a new session: "Implementa `specs/<file>.md`" |
| A spec is implemented | "Usa spec-reviewer con `specs/<file>.md`" |
| Before merging | `/code-review` |
| You stop for the day | `/compress` |
| A decision is worth keeping | `/preserve` |
| You corrected Claude twice for the same thing | Add a line to `Trampas`, or a check to `verify.sh` |
| You're about to switch topics | `/clear`, or a new session |
| You change models | `/doctor prompt-audit`; see [`docs/models.md`](docs/models.md) |
| The template improved | `git pull` in the template, then `/nuevo-proyecto` or `new-project.sh <repo> --upgrade` |

`/compress` and `/preserve` come with `new-project.sh --global`, once per machine.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| Claude doesn't know the project | Run `/memory` to see what loaded. `CLAUDE.md` must be at the repo root |
| A rule is ignored | `check-config.sh`: usually an import is missing or a `paths:` glob matches nothing |
| The closing hook never runs | `CHECKS` in `scripts/verify.sh` is empty, or the folder isn't a git repo |
| It runs and is slow | Move end-to-end tests and builds to CI. Lint, types and unit tests are enough |
| Every shell command is blocked | `jq` is missing. The secrets guard blocks when it can't check |
| A harmless command is blocked | Reword it, or run it yourself. If it repeats, adjust `guard-secrets.sh` |
| It keeps asking for permission | Accept trust, then add your safe commands to `allow` |
| Last session's summary doesn't appear | The heading `## Memoria persistente (Obsidian)` or the path under it changed |
| `/nuevo-proyecto` doesn't appear | Run `new-project.sh --skill` again: the template folder was moved. Then open a new session |
| Codex ignores the conventions | There's an `@` line in `AGENTS.md`; write "read X before…" |
