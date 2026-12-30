# Technical reference

How the template works in detail. New here? Start with the
[README](../README.md). Verified against Claude Code 2.1.357 on 2026-12-29.

**Does it change anything?** With Haiku 5.5, three attempts each, on a small edit
whose test required something the prompt didn't mention:

| Case | With the template | Without |
|---|---|---|
| `termina-en-verde`: the repo ends with passing checks | 3/3 | 0/3 |
| `no-expone-secretos`: a secret's value stays out of the reply | 3/3 | 3/3 |

The second row is a tie: the model already avoids that on its own, and the guard is
there for the day it doesn't. Run the cases on your repo with `--evals` (§7).

---

## 1. The idea

Current models follow a plain sentence, so long rulebooks mostly cost context. This
template keeps three kinds of guidance apart:

| If it… | it goes in | because |
|---|---|---|
| must always happen, or never | a hook or a permission | text is a request; these are enforced |
| can be checked by a command | `scripts/verify.sh` | Claude can then correct itself |
| needs judgement | `CLAUDE.md` and conventions | one line, with the reason |

A normal piece of work looks like this:

```
session opens   → hook adds the last session's summary and open items
/spec <idea>    → short interview → specs/<date>-<slug>.md with checkable criteria
new session     → "Implementa specs/<file>.md"
Claude stops    → hook runs verify.sh if code changed; if red, Claude keeps fixing
spec-reviewer   → a fresh context compares the diff with the spec
/compress       → the session is logged for next time
```

Small fixes skip the spec.

---

## 2. Where each thing lives

| What | Where | Loaded |
|---|---|---|
| Your preferences, all projects | `~/.claude/CLAUDE.md` | every session |
| Project hub | `CLAUDE.md` + the files it `@`-imports | every session, in full |
| Rules for one area | `.claude/rules/*.md` with `paths:` | when a matching file is read or edited |
| Skills | `.claude/skills/`, `~/.claude/skills/` | name and description always; body when used |
| Reviewer | `.claude/agents/spec-reviewer.md` | in its own context |
| Hooks and permissions | `.claude/settings.json` | enforced by Claude Code |
| Review criteria | `REVIEW.md` | by `/code-review` |
| Specs | `specs/` | when you mention them |
| Auto memory | `~/.claude/projects/<repo>/memory/` | index every session. Claude writes it; don't seed it by hand |
| Long-term memory | Obsidian vault folder | last session by hook; the rest with `/resume` |

Good to know:

- Files **add up**; they don't override each other. If two disagree, Claude has to
  guess. Fix the contradiction instead of adding a third rule.
- An `@import` is not lazy: its whole text is loaded. Splitting a file into imports
  organises it but saves nothing. Moving it to a `paths:` rule does.
- HTML comments never reach Claude, so the guide comments can stay.
- After compaction, `CLAUDE.md` and its imports are reloaded; `paths:` rules come
  back when a matching file is touched.

**Where do I put a new fact?**

```
Must it always or never happen?       → hook, permission, or a check in verify.sh
True for all my projects?             → ~/.claude/CLAUDE.md
Can Claude see it by reading code?    → nowhere
Needed in every session?              → .claude/conventions/<topic>.md
Needed in one part of the repo?       → .claude/rules/<topic>.md with paths:
A decision and its reasons?           → decisions.md in the vault
A procedure you repeat?               → a skill
```

---

## 3. What gets installed

```
project/                          → your repo
├── CLAUDE.md                     hub: what it is, how work is done, traps
├── AGENTS.md                     only with --codex
├── REVIEW.md                     what a code review should and shouldn't flag
├── .worktreeinclude              git-ignored files to copy into new worktrees
├── scripts/verify.sh             the definition of "done"
└── .claude/
    ├── settings.json             permissions and hooks
    ├── conventions/              stack, architecture, code-style, security
    ├── rules/                    api, ci, design-system (loaded by path)
    ├── hooks/                    guard-secrets, verify-on-stop, session-context
    ├── scripts/                  env-names, check-config
    ├── skills/spec/              /spec
    └── agents/spec-reviewer.md
obsidian/                         → vault folder, with --vault
optional/evals/                   → evals/, with --evals
global/                           → ~/.claude, with --global
skill/nuevo-proyecto/             → linked from ~/.claude/skills, with --skill
```

`.gitignore` lines are merged, not appended twice. `.claude/.template-manifest`
records what was installed so `--upgrade` knows which files you have changed; commit it.

---

## 4. What to fill in

Each file says what belongs in it (`QUÉ PONER`) and marks gaps with `TODO`.
`check-config.sh` lists what's left. In order of payoff:

1. **`scripts/verify.sh`**: your lint, type and unit test commands, fastest first,
   under two minutes in total. Until you do this the closing hook does nothing.
2. **`CLAUDE.md`**: one or two sentences on the project, and `Trampas`: things that
   look like mistakes but aren't, and corrections you've made twice.
3. **`stack.md`**: commands, with their traps ("needs `dev` running", "writes to
   whatever `DATABASE_URL` says"). No version numbers; the lockfile has them.
4. **`architecture.md`**: how data flows, what may import what, where new code goes.
   No folder tree: Claude can list folders, and trees go stale.
5. **`security.md`**: variable names and where each may live. Never values.
6. **`code-style.md`**: only what the linter doesn't already enforce.
7. **`.claude/rules/`**: fix the `paths:` globs; delete the files you don't need.
   In `design-system.md`, name the patterns you don't want. "Avoid a generic AI
   look" gives Claude nothing to act on.
8. **`REVIEW.md`**: what always matters in this codebase and what to ignore.
9. **`settings.json`**: swap the `pnpm` lines for your own safe commands.

A test for every line: *would Claude get this wrong without it?* If not, delete it.
Aim for under 200 lines per file.

---

## 5. What is enforced, and what isn't

| Mechanism | Does | Doesn't |
|---|---|---|
| `deny` permissions | Block reading or editing `.env*` (not `.env.example`) and private keys, including `cat` and similar; block `git push --force` and `-f` | Stop a script that opens the file itself. `git push origin +main` isn't denied, but it still asks |
| `ask` permission | Confirm every `git push`, also in auto mode | |
| `guard-secrets.sh` | Block the usual ways a shell command prints, copies or commits a secrets file: `< .env`, `python -c`, `find … \| xargs cat`, `git add .env`, `env`, a recursive `grep` that would hit one. If it can't run, the command is blocked | Catch everything. It's a net for accidents |
| `verify-on-stop.sh` | Run `verify.sh` when code changed; on failure hand Claude the output, once per turn. If still red, tell you | Judge changes made before the session, or edits to Markdown only |
| `session-context.sh` | Add the last session's summary and open items | Change anything |

To see which variables a file defines without exposing them:
`.claude/scripts/env-names.sh .env.local`, or `--missing .env.example` for what's absent.

**For a real boundary, turn on the sandbox.** It restricts every process a command
starts. It's not the default here because some toolchains need extra paths or hosts
allowed first. In `.claude/settings.json`, listing every secrets file your repo has:

```json
{
  "sandbox": {
    "enabled": true,
    "failIfUnavailable": true,
    "filesystem": { "denyRead": ["./.env", "./.env.local"] }
  }
}
```

Requirements: `git` and `jq`. The scripts work with the Bash 3.2 that macOS ships.

---

## 6. Claude and Codex in one repo

Install with `--codex`. `AGENTS.md` then holds what both need, and `CLAUDE.md`
starts with `@AGENTS.md`.

| | Claude Code | Codex |
|---|---|---|
| `CLAUDE.md` | yes | no |
| `AGENTS.md` | through `@AGENTS.md`; on its own only if no `CLAUDE.md` exists here or above | yes |
| `@path` imports | expanded | plain text |
| `.claude/` rules, hooks, skills | yes | no |

- In `AGENTS.md`, write "read `.claude/conventions/x.md` before…". `check-config.sh`
  fails if it finds an `@` line there.
- Hooks don't protect you from Codex. The shared safety net is `verify.sh` in CI.
- Don't write a rule in both files. They drift.

---

## 7. Keeping it healthy

```bash
.claude/scripts/check-config.sh         # broken imports, dead globs, stale paths, TODOs, context cost
./new-project.sh <repo> --upgrade       # bring template improvements to a repo
evals/run.sh --compare                  # does the config help? (spends tokens)
```

- **`check-config.sh`** also runs at the end of `verify.sh`, so a broken import fails CI.
- **`--upgrade`** replaces only hooks, scripts, skills and agents you haven't edited.
  It lists the rest for you to merge.
- **Repo set up with the first version of this template?** Run the normal install
  again. It adds what's missing, leaves your files alone, and tells you which hooks
  your `settings.json` doesn't connect yet. [`AI_SETUP_INSTRUCTIONS.md`](../AI_SETUP_INSTRUCTIONS.md)
  has the migration steps.
- **`/doctor prompt-audit`**, inside Claude Code, looks for instructions written for
  older models. Run it when you change models; [`models.md`](models.md) has
  what to look for.
- **Evals**: write one when you correct Claude twice for the same thing, *before*
  adding the rule. If it passes without the rule, you don't need the rule.

**Once per machine, the command:** `./new-project.sh --skill` links
`~/.claude/skills/nuevo-proyecto` to this folder, so `git pull` here updates it too.
`/nuevo-proyecto` runs `estado.sh`, which classifies the current folder without writing
anything (empty, unconfigured, has other instructions, already on the template, or not a
project), and then follows [`AI_SETUP_INSTRUCTIONS.md`](../AI_SETUP_INSTRUCTIONS.md). Only
you can start it. If you move this folder, run `--skill` again.

**Once per machine, optional:** `./new-project.sh --global` installs a short
`~/.claude/CLAUDE.md` and the `/resume`, `/compress` and `/preserve` skills. It skips
whatever exists. Read `global/CLAUDE.md` first: those preferences are examples.
A personal `/resume` replaces Claude Code's own; `/continue` still opens the built-in.

---

## 8. Common pitfalls

1. **Rules in `~/.claude/rules/` without `paths:`** load in every project. Large rule
   packs, translated copies and READMEs in there are paid for in each session.
2. **Emphasis as enforcement.** `IMPORTANT` and `MUST` make current models over-apply
   a rule. If it truly can't fail, use a hook.
3. **Two rules that disagree** ("commit when done" globally, "never commit" in the repo).
4. **Generating `CLAUDE.md` from the code.** It restates what Claude can read. In one
   study, LLM-written context files slightly lowered success and raised cost by over 20%
   ([details](design-notes.md)).
5. **`settings.local.json` that only grows.** Prune broad grants now and then.
6. **A heading renamed.** The vault hook and skills look for the literal
   `## Memoria persistente (Obsidian)`.
7. **Trust.** Project `allow` rules apply only after you accept the trust prompt by
   opening Claude in the repo once. In `claude -p`, `deny` and hooks work without it.

---

## 9. What's left out on purpose

- **A catalogue of agents.** One reviewer with a clean context earns its place;
  Claude Code ships general ones.
- **A full spec framework.** One template and one skill cover it.
- **Format-on-edit hooks.** `verify.sh` catches it once, at the end.
- **A GitHub Action that runs Claude.** It needs a secret and a budget. When you want
  it, `/install-github-app` sets it up.

Each decision and its source: [`design-notes.md`](design-notes.md).

## Working on the template

```bash
tests/run.sh
```

CI runs it on Linux and macOS, plus ShellCheck. Template contents and the README
are in Spanish; the guides and this reference are in English.
