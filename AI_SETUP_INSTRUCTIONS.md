# AI Setup Instructions — follow this to configure a project from the template

You are an AI assistant helping a user set up Claude Code configuration in their
repository using this template. Follow the phases **in order**. Do not skip the
dry run or the validation checklist.

Throughout this document:
- `TEMPLATE` = the absolute path of this template folder.
- `REPO` = the absolute path of the user's project.
- "Ask" = put a question to the user and wait for the answer.

---

## Hard rules (apply to every phase)

1. **Never overwrite an existing file** without the user's explicit approval for
   that specific file. If one exists, summarize its content and ask: merge,
   replace, or skip.
2. **Never read or print secret values.** For env files, list variable *names*
   only: `sed 's/=.*/=<valor>/' .env.example | grep -v '^#'`. Prefer
   `.env.example`; never open the contents of `.env` / `.env.local`. If the user
   pastes a secret, don't repeat it, and tell them to rotate it.
3. **Never commit, push, or change branches** unless the user asks.
4. **Never modify global config** (`~/.claude/settings.json`, `~/.claude/rules/`,
   `~/.claude/CLAUDE.md`) — this setup is per-project. Only `--memory` writes to
   `~/.claude/projects/…`, and only if the user opted in.
5. **Keep the heading `## Memoria persistente (Obsidian)` exactly as written.**
   The `/resume`, `/compress` and `/preserve` skills search for that literal text.
6. **Never invent facts.** Every statement in the generated files must come from
   the repo or from the user. If unknown: ask; if the user says "later", leave a
   `TODO:` marker and report it.
7. **Write file content in the language the user requested** (default: the
   language of the template files, Spanish). Keep code, paths, commands and the
   required heading unchanged.
8. **Don't run anything against production** (migrations, seeds, deploys).

---

## Phase 0 — Load context

Read, in this order:
1. `TEMPLATE/README.md` — the 5-layer model, §3 "what to fill in", §6 Claude↔Codex.
2. `TEMPLATE/examples/acme-notes/` — every file. This is the quality bar.
3. `TEMPLATE/project/` — the skeleton you'll fill (note each `QUÉ PONER` comment).

Confirm `REPO` exists and check its state:
```bash
git -C REPO status --short          # uncommitted changes? suggest committing first
ls -la REPO REPO/.claude 2>/dev/null
```
If `REPO/CLAUDE.md`, `REPO/AGENTS.md` or `REPO/.claude/` already exist, read them:
this is a **migration**, not a fresh setup. Their content is the first source of
answers, and you must merge into them rather than replace them.

---

## Phase 1 — Inspect the repo (before asking anything)

Gather everything you can so the interview is short. Record findings as
"detected" answers.

| Look at | To learn |
|---|---|
| `package.json` / `pyproject.toml` / `go.mod` / `Cargo.toml` / `Gemfile` / `pom.xml` | language, framework + version, scripts (dev, build, test, lint, typecheck, db) |
| Lockfile (`pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`, `bun.lockb`, `uv.lock`…) | package manager |
| `pnpm-workspace.yaml`, `turbo.json`, `nx.json`, `apps/`, `packages/` | monorepo layout |
| Top 2–3 levels of folders (skip `node_modules`, `.git`, build output) | architecture tree |
| Framework config (`next.config.*`, `vite.config.*`, `tailwind.config.*`, `tsconfig.json`) | routing style, styling, strictness |
| ORM / DB files (`drizzle.config.*`, `prisma/schema.prisma`, `migrations/`) | database + ORM |
| Auth libraries in dependencies | auth provider |
| `.github/workflows/` or other CI config | CI steps |
| `.env.example` (names only) | env vars |
| Design tokens (Tailwind theme, CSS variables in global CSS) | colors, fonts, breakpoints |
| Test config + test folders | test framework, where tests live |
| `git log --oneline -20` | commit message format and language |
| `README.md`, `docs/` | project description, domain vocabulary |
| Lint / format config | style rules already enforced (don't duplicate them) |

If the repo is empty, go to Phase 2 and ask everything.

---

## Phase 2 — Interview the user

Rules for asking:
- **Ask only what Phase 1 didn't answer.** For detected items, show your finding
  and ask for confirmation in one line ("Detected: Next.js 15, pnpm,
  Drizzle + Postgres. Correct?").
- **Batches of at most 5 questions**, one group at a time, in the order below.
- **Offer a default** for every question when you can.
- Accept "skip" (remove the section/file) and "later" (leave `TODO:`).
- If the user gave you a project document, mine it first and only ask the gaps.

### Group A — Setup options (always first)
1. Language for the generated files? (default: Spanish, matching the template)
2. Create the Obsidian vault folder? If yes: where do vault projects live?
   (default `~/Documents/Obsidian Vault/Areas/Work/Projects/`)
3. Seed the memory folder with the generic preferences? Show the 5 one-line
   summaries from `TEMPLATE/memory-seeds/MEMORY.md` so they can pick which to keep.
4. Will Codex (or another agent that reads `AGENTS.md`) work in this repo?
5. Project slug for the vault (lowercase, hyphens)? (default: repo folder name, lowercased)

### Group B — Project (→ `CLAUDE.md`)
1. What is the project, in 1–2 sentences? Who is it for? Who builds it?
2. Domain words Claude must know from the start (entities, product names)?

### Group C — Stack & commands (→ `stack.md`)
1. Confirm the detected stack; fill gaps: hosting/deploy, error tracking, analytics.
2. Confirm the detected commands. Does any have a trap (touches production,
   needs a TTY, conflicts with `dev`)?
3. Any scripts Claude must **never** run itself?

### Group D — Architecture (→ `architecture.md`)
1. Confirm the folder tree; ask the purpose of each folder you couldn't infer.
2. Mandatory paths for data (e.g. "all reads through `lib/db/queries.ts`")?
3. Import boundaries between layers/packages?

### Group E — Code style (→ `code-style.md`)
1. Naming rules (components, files, hooks, functions) — confirm what you saw.
2. Language/framework rules beyond the linter (e.g. "no `any`", "Server Components by default")?
3. What must be tested, and with what?
4. Commit format and language — confirm what you saw in `git log`.

### Group F — Design system (→ `design-system.md`) — skip if there's no UI
1. Does the project have a UI? If not → delete `design-system.md` and its `@` line.
2. Confirm detected color tokens; ask the *use* of each token you can't infer.
3. Fonts and their purpose; breakpoints; desktop vs mobile layout.
4. Accessibility minimums (default: 4.5:1 contrast, 44px touch targets, visible focus).

### Group G — Security (→ `security.md`, `settings.json`)
1. Confirm env var names and where each may live (client / server / deploy secret).
   Never ask for values.
2. Authorization model: where are permissions checked?
3. Values that must be computed server-side (prices, credits, limits, roles)?
4. Which generic rules in the template apply (CI pinning, dependency audit,
   exact versions)? Which dependencies need exact versions?
5. Commands Claude may run without asking (for `settings.json` → `allow`)?

### Group H — Extras (→ extra conventions, `.claude/rules/`)
1. Other topics Claude needs every session (state management, domain model,
   content structure, i18n…)? Each becomes `.claude/conventions/<topic>.md`.
2. Rules that only matter in one folder (API, DB migrations, CI)? Each becomes
   `.claude/rules/<topic>.md` with a `paths:` glob matching real folders.

### Group I — Operating rules (→ `AGENTS.md` if Codex, otherwise `CLAUDE.md`)
1. Invariants no agent may break?
2. Data that tests or scripts must never touch (production DB, real user data…)?

---

## Phase 3 — Install the skeleton

1. Dry run with the flags chosen in Group A, and **show the output to the user**:
   ```bash
   TEMPLATE/new-project.sh REPO <slug> [--vault] [--memory] --dry-run
   ```
2. Wait for approval. For files listed as "already existed", decide per file with
   the user (Hard rule 1).
3. Run it for real (same command without `--dry-run`).
4. The script fills `{{PROJECT}}` with the repo folder name. If the user wants a
   different display name, replace it in the copied files.
5. If the vault lives somewhere other than the default, the script won't put it
   there: create the folder manually from `TEMPLATE/obsidian/` (replace
   `{{PROJECT}}`, `{{SLUG}}`, `{{DATE}}`) and fix the path in `CLAUDE.md`.

---

## Phase 4 — Fill each file

Use the answers from Phases 1–2. Match the level of detail of
`examples/acme-notes/`. Remove every `<!-- QUÉ PONER … -->` guide comment once a
file is filled.

| File | Fill with | Rules |
|---|---|---|
| `CLAUDE.md` | Group B; the `@` list = exactly the convention files that exist | Keep the vault heading verbatim; fix the vault path if non-default |
| `.claude/conventions/stack.md` | Phase 1 scripts + Group C | Real commands only; flag traps inline |
| `.claude/conventions/architecture.md` | Phase 1 tree + Group D | Tree only as deep as needed; one-line purpose per folder |
| `.claude/conventions/code-style.md` | Group E | Only what differs from global rules / linter; no generic advice |
| `.claude/conventions/design-system.md` | Group F | Token → value → use; delete file + `@` line if no UI |
| `.claude/conventions/security.md` | Group G | Names only, never values; delete generic rules that don't apply |
| `.claude/conventions/<extra>.md` | Group H | Add an `@` line in `CLAUDE.md` for each |
| `.claude/rules/<topic>.md` | Group H | `paths:` must match real folders; delete `api.md` if unused |
| `.claude/settings.json` | Group G.5 | Valid JSON; keep the `.env` deny rules; no broad grants like `Bash(*)` or `git push` |
| `AGENTS.md` | Groups B, C, I (only if Codex) | **No `@` lines.** List convention files as "read X before…". Then reduce `CLAUDE.md` to `@AGENTS.md` + the `@.claude/conventions/…` lines + vault section (README §6). No Codex → delete `AGENTS.md` |
| `gitignore.snippet` | — | Append to `REPO/.gitignore` (create it if missing), skipping lines already there; then delete the snippet |
| Vault `_index.md` | Group B (Objetivo) + one-line stack | Leave Convenciones / Referencia rápida empty; add real `- [ ]` pendientes |
| Vault `decisions.md`, `sessions.md` | — | Leave as installed |
| Memory seeds | Group A.3 | Delete the seeds the user rejected and their lines in `MEMORY.md` |

**Migration case** (files already existed): move existing content into the
matching convention file instead of duplicating it, keep the user's wording, and
show the user what moved where.

---

## Phase 5 — Validate

Run these and fix anything that fails before reporting:

```bash
cd REPO
grep -rn '{{' CLAUDE.md AGENTS.md .claude/ 2>/dev/null          # expect: nothing
grep -rn 'TODO' CLAUDE.md AGENTS.md .claude/ 2>/dev/null         # expect: only items the user deferred
grep -rn 'QUÉ PONER' CLAUDE.md AGENTS.md .claude/ 2>/dev/null    # expect: nothing
grep -n '^## Memoria persistente (Obsidian)$' CLAUDE.md           # expect: present (if vault used)
grep -n '^@' AGENTS.md 2>/dev/null                                # expect: nothing
jq . .claude/settings.json >/dev/null && echo "settings OK"
cat CLAUDE.md .claude/conventions/*.md | wc -l                    # expect: ideally < 400
```

Also check by reading:
- [ ] Every `@.claude/conventions/x.md` line in `CLAUDE.md` points to an existing
      file, and every file in `.claude/conventions/` has an `@` line.
- [ ] Every `paths:` glob in `.claude/rules/` matches at least one real path.
- [ ] No secret values anywhere (only variable names).
- [ ] No contradictions between files (e.g. two different commit formats).
- [ ] Nothing in the files that the user didn't say or the repo doesn't show.
- [ ] `.gitignore` contains `.claude/settings.local.json` and `.claude/worktrees/`.

---

## Phase 6 — Hand off

Give the user:
1. **Files created / changed** — one line each, with what's in it.
2. **Open TODOs** — file and what's missing.
3. **Decisions you made on their behalf** — defaults accepted, sections removed.
4. **Next steps:**
   - Review with `git diff`.
   - Open a new Claude session and ask "What do you know about this project?"
   - Run `/resume` if the vault was set up.
   - Commit `CLAUDE.md`, `AGENTS.md` (if kept), `.claude/`, `.gitignore`.

Do not commit. Offer to, if the user wants.
