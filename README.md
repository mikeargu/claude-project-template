# Claude Project Template

A drop-in skeleton for setting up Claude Code in a new project: layered
instructions, an Obsidian vault for long-term memory, seed memories, and an
installer script. `examples/acme-notes/` shows every file filled in for a
fictional app.

**Setting up a project with an AI assistant?** Start with
[`USER_GUIDE.md`](USER_GUIDE.md) — it has the steps and the prompt to paste. The
AI follows [`AI_SETUP_INSTRUCTIONS.md`](AI_SETUP_INSTRUCTIONS.md).

---

## 1. How the system works — the 5 layers

Claude Code assembles its context from several places. From most general to most
specific:

| # | Layer | Where | Loaded when | What belongs there |
|---|-------|-------|-------------|--------------------|
| 1 | **Global rules** | `~/.claude/rules/**/*.md` | Every session, every project. Files with `paths:` frontmatter load **only** when Claude touches a matching file | Universal coding standards (error handling, security checklist, git format) |
| 2 | **Global tooling** | `~/.claude/settings.json` (hooks, plugins), `~/.claude/skills/`, `~/.claude/agents/`, `~/.claude/commands/` | Hooks run on every tool call; skills/agents load on demand | Behavior that must be *enforced* (hooks) or *invoked* (skills like `/resume`) |
| 3 | **Project instructions** | `<repo>/CLAUDE.md` + `@`-imported `<repo>/.claude/conventions/*.md` | Every session in that repo. `@path` imports are inlined at load time | Stack, commands, architecture, design system, project security rules |
| 3b | **Project path-scoped rules** *(optional)* | `<repo>/.claude/rules/*.md` with `paths:` frontmatter | Only when matching files are touched | Rules for one area of the repo (e.g. `src/app/api/**`) |
| 4 | **Auto-memory** | `~/.claude/projects/<path-slug>/memory/` (`MEMORY.md` index + one file per fact) | `MEMORY.md` every session; individual files recalled when relevant | Things learned *while working*: feedback, gotchas, live project facts |
| 5 | **Obsidian vault** | `~/Documents/Obsidian Vault/Areas/Work/Projects/<slug>/` | Only when you run `/resume`, `/compress`, `/preserve` | Long-form: project index, decision log, session log, deep reference docs |

Plus per-machine permissions in `<repo>/.claude/settings.local.json` (never committed).

`<path-slug>` = the repo's absolute path with every non-alphanumeric character
turned into `-` (e.g. `/Users/me/Developer/acme-notes` → `-Users-me-Developer-acme-notes`).

### Load order for a session

```
~/.claude/rules/<always-on>/*.md     ── always (no paths: frontmatter)
~/.claude/rules/<language>/*.md      ── only when a matching file is touched
<repo>/CLAUDE.md
  └─ @.claude/conventions/*.md       ── always (inlined)
<repo>/.claude/rules/*.md            ── only when a matching file is touched
~/.claude/projects/<path-slug>/memory/MEMORY.md
SessionStart hook output
```

**Precedence:** more specific wins. Project `CLAUDE.md` overrides global rules;
memory feedback overrides defaults. When two layers contradict each other,
Claude has to guess — avoid contradictions.

### How the Obsidian skills find the vault

`/resume`, `/compress` and `/preserve` look in the repo's `CLAUDE.md` for a
section titled exactly **"Memoria persistente (Obsidian)"** and use the path
written there. Without it they guess
`~/Documents/Obsidian Vault/Areas/Work/Projects/<folder-name>/`. Keep that heading.

| Skill | Reads / writes | Use it when |
|-------|----------------|-------------|
| `/resume` | reads `_index.md`, `decisions.md`, last 3 entries of `sessions.md` | starting a session |
| `/compress` | prepends an entry to `sessions.md` | ending a session |
| `/preserve` | appends to `_index.md` (Convenciones / Referencia rápida) or `decisions.md` | "remember this forever" |

### Which file for which kind of fact

```
Is it true for ALL my projects?
├─ yes → is it a coding standard?          → ~/.claude/rules/common/
│        is it a preference about Claude?  → ~/.claude/CLAUDE.md (or memory seeds)
└─ no  → is it stable & documentable?
         ├─ yes → short & needed every session → .claude/conventions/<topic>.md
         │        only for some folders         → .claude/rules/<topic>.md (paths:)
         │        long reference / history      → vault reference/ or decisions.md
         └─ no (learned mid-task, may change)   → auto-memory (Claude writes it)
```

---

## 2. What's in this template

```
claude-project-template/
├── README.md                    ← this file
├── USER_GUIDE.md                ← for the human: steps + prompt to give the AI
├── AI_SETUP_INSTRUCTIONS.md     ← for the AI: phases, questions, files, checks
├── new-project.sh               ← copies the skeleton into a repo
├── project/                     ← goes into the repo root
│   ├── CLAUDE.md
│   ├── AGENTS.md                ← optional, only if Codex also works in the repo
│   ├── gitignore.snippet
│   └── .claude/
│       ├── settings.json
│       ├── conventions/
│       │   ├── stack.md
│       │   ├── architecture.md
│       │   ├── code-style.md
│       │   ├── design-system.md
│       │   └── security.md
│       └── rules/
│           └── api.md
├── obsidian/                    ← goes into the vault project folder
│   ├── _index.md
│   ├── decisions.md
│   └── sessions.md
├── memory-seeds/                ← generic feedback memories
│   ├── MEMORY.md
│   └── feedback_*.md
└── examples/
    └── acme-notes/              ← fictional project, every file filled in
        ├── CLAUDE.md
        └── .claude/
            ├── conventions/     ← the 5 base files + state-management.md + domain-model.md
            └── rules/api.md
```

`examples/` is reference only: `new-project.sh` never copies it.

---

## 3. What to fill in, file by file

Every template file has a `<!-- QUÉ PONER -->` comment at the top and `TODO`
markers where your information goes. `{{PROJECT}}`, `{{SLUG}}` and `{{DATE}}` are
filled automatically by `new-project.sh`. Delete the guide comments once done.

### `CLAUDE.md` — the hub (always loaded)

| Section | What you add | Example (acme-notes) |
|---|---|---|
| `## Proyecto` | 1–3 sentences: what it is, who it's for, who builds it, any domain words Claude must know from line one | "Collaborative notes app for small teams. Each team is a *workspace*…" |
| `@` import list | One line per convention file you keep. Remove lines for files you delete, add lines for new ones | 7 imports, including `state-management.md` and `domain-model.md` |
| `## Memoria persistente (Obsidian)` | Only the vault path, if yours differs. **Don't rename the heading** | `.../Projects/acme-notes/` |

### `.claude/conventions/stack.md` (always loaded)

| Section | What you add |
|---|---|
| `# Comandos` | Every script Claude should run (dev, build, lint, typecheck, test, DB, seed) with what it does. Flag traps: touches production, needs a TTY, conflicts with another process |
| `# Stack técnico` | One line per piece: framework (+ version when it matters), language, styling, state, database, ORM, auth, deploy, error tracking, CI |

### `.claude/conventions/architecture.md` (always loaded)

| Section | What you add |
|---|---|
| Folder tree | Only down to the level Claude needs to know *where new code goes*, with a one-line purpose per folder |
| `## Flujo de datos` | How reads and writes travel through the app, and which layer is mandatory (e.g. "all reads go through `lib/db/queries.ts`") |
| `## Límites entre capas` | Which folder may import from which; where permission checks live |

### `.claude/conventions/code-style.md` (always loaded)

Only what **differs from or sharpens** your global rules — don't repeat them.

| What you add | Example |
|---|---|
| Naming for components, files, hooks, actions | `NoteCard.tsx`, `use-autosave.ts`, `createNote` |
| Language rules | strict TS, no `any` |
| Framework patterns | Server Components by default |
| What gets tested and with what | Vitest for `lib/`, Playwright for critical flows |
| Commit format and language | imperative, < 72 chars, Spanish |

### `.claude/conventions/design-system.md` (always loaded — delete if no UI)

| What you add | Example |
|---|---|
| Color tokens: name → value → use | `accent` → `#2F6FEB` (CTAs) |
| Fonts and what each is for | Inter for UI, a serif for content |
| Breakpoints and layout per size | sidebar 260px on `lg+`, drawer on mobile |
| Accessibility minimums | contrast 4.5:1, 44px touch targets, visible focus |

### `.claude/conventions/security.md` (always loaded)

| Section | What you add |
|---|---|
| Env var table | Variable **names only, never values**, and where each may live (client / server / deploy secret) |
| Rules | Keep the generic base that applies (secrets, server-side authorization, `.env` inspection, logging, CI, supply chain); delete the rest; add project rules (e.g. "every action starts with `requireMember()`") |
| Supply chain | Which dependencies must use exact versions |

### Extra conventions (optional, always loaded)

Add a file + an `@` line in `CLAUDE.md` for anything Claude needs every session.
The example has two:
- `state-management.md` — what state lives where (server, global UI store, URL, forms) and the store list.
- `domain-model.md` — glossary, business rules and naming of entities, so Claude doesn't invent names or break invariants.

### `.claude/rules/api.md` (path-scoped)

| What you add |
|---|
| Set `paths:` to the folder the rules apply to |
| Long rules that only matter there (API validation, webhook signatures, DB migrations, CI files). Create more files (`db.md`, `ci.md`) the same way |

### `.claude/settings.json` (committed, shared)

| What you add |
|---|
| `allow`: safe commands Claude may run without asking (lint, test, typecheck, read-only git) |
| `deny`: things never allowed (reading `.env` files, force push). Personal approvals go to `settings.local.json`, which is git-ignored |

### `AGENTS.md` (only if Codex also works in the repo)

| What you add |
|---|
| The project description, operating rules and commands (moved out of `CLAUDE.md`) |
| A plain "read `.claude/conventions/x.md` before…" list — **no `@` lines** (Codex doesn't expand them) |
| Then reduce `CLAUDE.md` to `@AGENTS.md` + the `@.claude/conventions/…` lines + the vault section. See §6 |

### `gitignore.snippet`

Nothing to fill in: append it to `.gitignore` and delete it.

### Vault: `obsidian/_index.md`

| Section | What you add |
|---|---|
| `## Objetivo` | What the project must achieve |
| `## Stack` | One-line summary (details stay in the repo conventions) |
| `## Convenciones`, `## Referencia rápida` | Leave empty — `/preserve` fills them |
| `## Mapa del proyecto` | Links to `reference/` docs as you add them |
| `## Pendientes` | `- [ ]` checkboxes; `/resume` shows them |

### Vault: `obsidian/decisions.md` and `sessions.md`

Nothing up front. `/preserve` adds dated decisions (what, why, rejected
alternatives); `/compress` prepends a session entry in the format shown in the
`sessions.md` comment.

### `memory-seeds/`

Generic preferences about how Claude should work with you (no auto-commit, never
print secrets, no build while dev runs, no scripts against production, measure
before guessing). Edit or delete to match yours; keep `MEMORY.md` with one line
per file. Each file: frontmatter `name` / `description` / `metadata.type`, then
the rule, a **Why:** and a **How to apply:**.

---

## 4. Using it on a new project

```bash
~/Developer/claude-project-template/new-project.sh <repo-dir> <slug> [--vault] [--memory] [--dry-run]
```

- Copies `project/` into the repo. **Never overwrites** — existing files are skipped and listed.
- Fills `{{PROJECT}}` (repo folder name), `{{SLUG}}` and `{{DATE}}`.
- `--vault` creates `~/Documents/Obsidian Vault/Areas/Work/Projects/<slug>/` from `obsidian/`.
- `--memory` seeds `~/.claude/projects/<path-slug>/memory/` from `memory-seeds/`.
- `--dry-run` shows what it would create without writing anything.

Then:

1. Fill each file following §3 (compare with `examples/acme-notes/`).
2. `cat gitignore.snippet >> .gitignore && rm gitignore.snippet`
3. No Codex? `rm AGENTS.md`. With Codex: see §6.
4. Open Claude in the repo and run `/resume` — it should find the vault folder.
5. Commit `CLAUDE.md` and `.claude/` (`settings.local.json` and `worktrees/` stay ignored).

Budget: keep `CLAUDE.md` + all `@`-imported conventions under ~400 lines. All of
it is paid for in every session. Long docs go to the vault's `reference/`.

---

## 5. Common pitfalls in a global setup

Worth checking on any machine that uses this template:

1. **Translated rule sets in `~/.claude/rules/`** (e.g. a `zh/` copy of `common/`)
   load the same rules twice in every session. Keep one language; move the rest
   out of `rules/`.
2. **Non-rule files in `~/.claude/rules/`** (like an installer `README.md`) are
   loaded as rules. Keep only rules there.
3. **Domain rules without `paths:`** (e.g. web/frontend rules) load even in
   projects that don't use them. Add a header like:
   ```yaml
   ---
   paths: ["**/*.tsx", "**/*.jsx", "**/*.css", "**/*.html"]
   ---
   ```
4. **Global vs project contradictions** (commit language, whether to push,
   mandatory workflows, outdated model names). Put your real preferences in a
   short `~/.claude/CLAUDE.md`, or fix the rule files.
5. **Cross-project preferences stuck in one project's memory.** If a preference
   applies everywhere, move it to `~/.claude/CLAUDE.md` or `memory-seeds/`.
6. **`settings.local.json` that grows forever.** Every "always allow" click adds a
   line; prune stale paths and broad grants (e.g. `git push *`) now and then.
7. **Every convention `@`-imported.** Long rules that only matter for one folder
   cost context in every session; make them path-scoped `.claude/rules/` files.
8. **`~/.claude/AGENTS.md`** is read by neither agent: Claude doesn't auto-load
   `AGENTS.md`, and Codex looks in `~/.codex/`.
9. **Hook logs that never rotate** (command or cost logs in `~/.claude/`) grow
   without limit.

---

## 6. CLAUDE.md ↔ AGENTS.md compatibility (Claude + Codex in one repo)

| | Claude Code | Codex |
|---|---|---|
| Reads `CLAUDE.md` | ✅ automatically | ❌ |
| Reads `AGENTS.md` | ❌ not on its own — only via `@AGENTS.md` inside `CLAUDE.md` | ✅ automatically |
| Expands `@path` imports | ✅ (nested too) | ❌ sees them as plain text |
| `paths:` frontmatter in `.claude/rules/` | ✅ | ❌ ignores `.claude/` |
| Hooks, skills, `/resume` etc. | ✅ | ❌ |

What follows from this:

- **`CLAUDE.md` must exist** even if it's just `@AGENTS.md`. Without it Claude sees nothing.
- **The `@.claude/conventions/…` lines go in `CLAUDE.md`**, not in `AGENTS.md`.
  In `AGENTS.md`, name the files with a plain "read `.claude/conventions/x.md`
  before…" instruction.
- **Claude-only bits stay in `CLAUDE.md`**: the "Memoria persistente (Obsidian)"
  section and anything about hooks, skills or MCP.
- **Path-scoped rules are Claude-only.** If a rule must also bind Codex, put it
  in `AGENTS.md` or in a convention file `AGENTS.md` tells Codex to read.
- **Tools may write into `AGENTS.md`.** Some frameworks (e.g. recent Next.js
  `next dev`) insert their own block; leave it, it re-appears if removed.
- Keep one source of truth: don't paste the same rule into both files — they drift.
