# User Guide — Setting up a project with this template (AI-assisted)

This guide is for **you**, the person setting up the project. An AI assistant
(Claude Code, Codex, or similar) does the heavy lifting: it inspects your repo,
asks you what it can't figure out, runs the installer, and fills every file.
Your job is to answer its questions and review the result.

Time: ~15–30 minutes.

---

## What you'll end up with

| Where | What | Why |
|---|---|---|
| `<repo>/CLAUDE.md` | Short project hub | Claude reads it in every session |
| `<repo>/.claude/conventions/*.md` | Stack, architecture, code style, design system, security | The rules Claude follows in this repo |
| `<repo>/.claude/rules/*.md` | Rules for specific folders (optional) | Only loaded when those folders are touched |
| `<repo>/.claude/settings.json` | Shared permissions | Safe commands allowed, secrets blocked |
| `<repo>/AGENTS.md` | Same rules for Codex (optional) | Only if Codex also works in the repo |
| Obsidian vault folder (optional) | `_index.md`, `decisions.md`, `sessions.md` | Long-term memory for `/resume`, `/compress`, `/preserve` |
| `~/.claude/projects/<…>/memory/` (optional) | Seed preferences | How you like Claude to work with you |

See `README.md` for how these layers fit together and
`examples/acme-notes/` for a fully filled-in example.

---

## Before you start

1. **The repo exists.** It can be empty or an existing codebase — the AI reads
   what's there to ask fewer questions.
2. **Commit or stash your work.** The installer never overwrites files, but a
   clean git state makes the AI's changes easy to review (`git diff`).
3. **Have these answers roughly in mind** (the AI will ask; "I don't know yet" is fine):
   - What the project is and who it's for, in one or two sentences.
   - Stack: framework, language, database, auth, hosting.
   - Whether it has a UI (and if so: colors, fonts, breakpoints).
   - Commit message format and language.
   - Rules that must never be broken (e.g. "all DB access goes through X").
   - Whether you use an Obsidian vault, and where.
   - Whether Codex or another agent will also work in this repo.
4. **Never paste secret values** (API keys, passwords, connection strings) to the
   AI. It only needs variable *names*.

---

## Steps

### 1. Open your AI assistant in the project folder

```bash
cd <path-to-your-repo>
claude            # or: codex
```

### 2. Paste the prompt below

Replace the values in `<…>` first.

### 3. Answer the questions

The AI asks in small batches, grouped by topic, and proposes a default when it
can infer one from your code. You can answer:
- with the actual info,
- "use your suggestion",
- "skip" (the section is removed instead of left as a placeholder),
- "later" (it leaves a `TODO` and lists it at the end).

### 4. Approve the installer run

The AI shows you a **dry run** of the installer (which files it would create)
before writing anything. Approve it, or tell it what to change.

### 5. Review what it wrote

When the AI finishes it gives you a summary of every file and any open `TODO`s.
Then:

```bash
git status
git diff
```

Read `CLAUDE.md` and the files in `.claude/conventions/` once. They're short on
purpose. If something is wrong, tell the AI ("the database is MySQL, not Postgres").

### 6. Test it

Open a **new** Claude session in the repo and ask:

> What do you know about this project? What rules do you follow here?

It should describe your project and conventions without reading any files. If
you set up the vault, run `/resume` — it should find the vault folder.

### 7. Commit

Commit `CLAUDE.md`, `AGENTS.md` (if kept), `.claude/` and `.gitignore`.
`.claude/settings.local.json` and `.claude/worktrees/` stay ignored.
The AI won't commit for you unless you ask it to.

---

## The prompt to paste

```text
Set up Claude Code configuration for this project using my template.

Template folder: <ABSOLUTE PATH TO claude-project-template>
Project repo:    <ABSOLUTE PATH TO THIS REPO>

Before doing anything, read these files in the template folder, in this order:
1. AI_SETUP_INSTRUCTIONS.md  — your step-by-step procedure. Follow it exactly.
2. README.md                 — how the system works and what goes in each file.
3. examples/acme-notes/      — what a finished setup looks like.

Then follow AI_SETUP_INSTRUCTIONS.md phase by phase:
- Inspect my repo first and only ask me what you can't find out yourself.
- Ask your questions in small batches and propose defaults when you can.
- Show me the installer dry run before writing any file.
- Never overwrite existing files, never print secret values, never commit.
- Finish with the validation checklist and a summary of what you wrote and
  what's still TODO.

Write the content of the project files in <LANGUAGE, e.g. Spanish / English>.
```

### Optional add-ons to the prompt

Append any of these lines if they apply:

```text
- Also create the Obsidian vault folder (use --vault). My vault projects live in: <PATH>
- Also seed the memory folder with the generic preferences (use --memory).
- Codex also works in this repo: set up AGENTS.md as described in README §6.
- This repo has no UI: remove design-system.md.
- Here is a document describing the project, use it to answer what you can: <PATH>
```

---

## Updating later

Conventions change. You don't need the setup procedure again — just tell
Claude in the repo:

> Update `.claude/conventions/<file>.md`: <what changed>.

For a decision worth remembering, use `/preserve`; at the end of a work session,
`/compress`.

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| New session doesn't know the project | `CLAUDE.md` missing or not at the repo root | Make sure it's at `<repo>/CLAUDE.md` |
| A convention is ignored | Its `@` line is missing from `CLAUDE.md` | Add `@.claude/conventions/<file>.md` |
| `/resume` can't find the vault | Heading renamed or path wrong | The heading must be exactly `## Memoria persistente (Obsidian)` |
| Codex ignores the conventions | `@` lines inside `AGENTS.md` | Codex doesn't expand them; list the files as "read X before…" |
| Rules for one folder never apply | `paths:` glob doesn't match real folders | Fix the glob in `.claude/rules/<file>.md` |
| Sessions feel slow / context fills fast | Too much always-loaded text | Keep `CLAUDE.md` + conventions under ~400 lines; move long docs to the vault |
