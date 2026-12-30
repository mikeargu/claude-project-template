# Setup instructions for the AI assistant

You are configuring Claude Code in a user's repository from this template.
`TEMPLATE` is this folder and `REPO` is the user's project, both absolute paths.

**Done means:** `check-config.sh` reports 0 errors, `scripts/verify.sh` runs the
project's real checks, every statement in the files comes from the repo or the user,
and the user knows what is still open.

## Ground rules

- **Leave existing files alone** until the user agrees, file by file, to merge or
  replace. The installer never overwrites; you shouldn't either.
- **Don't read or print secrets.** For variable names use
  `TEMPLATE/project/.claude/scripts/env-names.sh <file>`. Text-replacing the values
  with `sed` leaks multi-line ones. If the user pastes a secret, don't repeat it, and
  suggest rotating it.
- **Don't commit, push or switch branches** unless asked.
- **Don't touch `~/.claude`.** `--global` and `--skill` are separate, once-per-machine
  steps that the user has to ask for.
- **Don't guess.** If neither the repo nor the user knows, leave a `TODO` and report it.
- **Don't run anything that writes to production.**
- **Keep the heading `## Memoria persistente (Obsidian)` as it is**, whatever the
  language of the files. A hook and three skills look for it.

## 1. Read

`TEMPLATE/docs/reference.md` (§2 where things go, §4 what to fill in), then
`TEMPLATE/examples/acme-notes/` for the expected level of detail. In `REPO`: git
status, and any existing `CLAUDE.md`, `AGENTS.md`, `.claude/`,
`.cursor/rules`, `GEMINI.md` or `.github/copilot-instructions.md`. If
there are some, this is a migration: see the end.

## 2. Inspect the repo

Find out what you can so the interview is short:

- **Commands:** manifest scripts, `Makefile`, and above all the CI workflows: they
  show what the team already treats as "passing". Lockfile for the package manager.
- **Boundaries:** where data is read and written, where permissions are checked,
  what imports what.
- **Conventions the linter doesn't enforce:** read a few recent files, the tests and
  `git log --oneline -20`.
- **Traps:** comments such as "don't", "hack", "on purpose"; reverted commits; the
  README's setup notes.
- **Variables:** names from `.env.example`.
- **UI:** design tokens in the theme or CSS, if there is a UI.

Run the candidate check commands. A command that fails today, or that takes minutes,
doesn't go into `verify.sh` without telling the user.

## 3. Ask

Show what you found in a few lines for confirmation. Then ask only what's missing, in
small groups and with a suggested answer. The questions that matter most:

1. Which of these commands decide that a change is done?
2. What looks like a mistake here but is on purpose? What do you keep correcting?
3. What needs your approval first? What may I decide alone?
4. What must never happen? (Each answer is a candidate for a `deny`, a hook or a check
   rather than a sentence.)
5. Obsidian memory, and where? Does Codex work here too? Evals?

"Skip" removes the section. "Later" leaves a `TODO`.

## 4. Install

```bash
TEMPLATE/new-project.sh REPO <slug> [--vault | --vault-root <dir>] [--codex] [--evals] --dry-run
```

Show the output, get a yes, and run it without `--dry-run`. Pass on whatever it lists
under "Atención".

## 5. Fill in

Work through §4 of `TEMPLATE/docs/reference.md` in order. For each line you write, ask whether Claude would get
it wrong without it. In particular:

- **`scripts/verify.sh`**: the commands from question 1, fastest first.
- **`.claude/settings.json`**: replace the `pnpm` lines with this project's safe,
  read-only or repeatable commands. Avoid wildcards that allow anything
  (`Bash(npm run *)` also allows `npm run deploy`).
- **`.claude/rules/`**: globs that match real files. Delete the rules that don't apply;
  no UI means no `design-system.md`.
- **Extra topics**: needed every session → `.claude/conventions/<topic>.md` plus its
  `@` line in `CLAUDE.md`. Needed in one area → `.claude/rules/<topic>.md`.
- **CI**: if there's a workflow, propose that it run `./scripts/verify.sh`, so local
  and CI can't disagree. Don't edit it without a yes.
- **`AGENTS.md`**: plain "read X before…" lines, no `@`. Remove its HTML comments;
  Codex sees them.

Plain sentences, each with its reason when it isn't obvious. No capitals for emphasis.
No folder trees, versions or generic advice.

## 6. Check

```bash
cd REPO
.claude/scripts/check-config.sh     # 0 errors; read every warning
./scripts/verify.sh                 # green, or red for a reason the user knows
git status --short                  # only what you meant to change
```

Then try the closing hook. With `verify.sh` green:

```bash
echo '{"session_id":"setup-check"}' | .claude/hooks/verify-on-stop.sh; echo "exit $?"   # exit 0
```

Read the files once more for contradictions, and for anything neither the user nor the
repo said.

## 7. Hand off

Tell the user, briefly:

- what you created or changed, and what you decided for them;
- what is still `TODO`, and anything you couldn't check;
- to open a new session and ask "What do you know about this project, and how do you
  know a change is done?";
- which files to commit. Offer to do it; don't do it unasked.

## Migrating a repo that already has a configuration

1. Run the installer as in step 4. It adds what's missing and lists what it kept.
2. **`settings.json`**: if it was kept, merge the `hooks` block and the `deny` rules from
   `TEMPLATE/project/.claude/settings.json` into it. Without that the hooks do nothing.
3. **`CLAUDE.md`**: keep the user's words. Add the sections it lacks. Convert its
   checklists into `verify.sh`, and its "never" rules into permissions where possible.
4. **Remove what has aged**, showing the user each removal:
   [`docs/models.md`](docs/models.md) lists the patterns.
5. **From the first version of this template:**
   - `conventions/design-system.md` is now `rules/design-system.md`. Move the user's
     content there, delete the old file and its `@` line.
   - Folder trees in `architecture.md` and versions in `stack.md` can go.
   - In `security.md`, replace the `sed` command with `env-names.sh`. If it was ever
     used on a file with a multi-line value, suggest rotating that value.
   - Memories copied from `memory-seeds/` still work; the same preferences now ship in
     `global/CLAUDE.md`.
6. Later improvements to hooks, scripts and skills arrive with `--upgrade`.
