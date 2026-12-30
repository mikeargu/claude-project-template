# Choosing a model, and what to stop telling it

Checked 2026-12-29 against the pages linked at the end. Prices are per million
input / output tokens on the API.

## Which one

| Model | Price | Default effort | Use it for |
|---|---|---|---|
| Opus 5.6 (`opus`) | $4 / $20 | medium | The default for most work: features, debugging, design |
| Sonnet 5.6 (`sonnet`) | $2 / $10 | medium | Well-scoped coding: a clear spec, a known pattern |
| Haiku 5.5 (`haiku`) | from $0.10 / $0.50 | medium | High volume and simple subagents: searching, summarising |
| Fable 5.2 (`fable`) | $8 / $40 | high | The hardest long-running work, once Opus has fallen short |

**Effort** controls how much the model thinks and checks. It replaces phrases such as
"think step by step" or "be thorough".

| Effort | When |
|---|---|
| low | Quick edits you'll review yourself |
| medium | A scoped feature |
| high | Bugs, edge cases, reviews |
| xhigh, max | Hard autonomous work. Measure first: it isn't always better |

Subagents use the main session's model unless their file sets `model:`. For search or
research, setting it to a cheaper one is the easiest saving there is.

## How the two differ in practice

| | Opus 5.6 | Sonnet 5.6 |
|---|---|---|
| Tends to | Research more than needed, check in when it could go on | Ask too much, or change things you didn't ask for |
| Reports | Concise already | May leave out details that matter |
| At low effort | Holds up well | Checks its own work less |
| Format rules | Followed literally | Followed very literally: a ban applies everywhere |
| What helps | Say which decisions are its own | Say what's out of scope and what the report must include |

This is why the template's `CLAUDE.md` lists the few actions that need approval and
says to decide the rest: it answers both habits in one line.

Claude Code already carries its own guidance for these models. Add a line only for
something you have seen go wrong.

## What to delete from older instructions

| Pattern | Why | Instead |
|---|---|---|
| `CRITICAL`, `MUST`, `NEVER` in capitals | Applied too broadly | A plain sentence with its reason; a hook if it can't fail |
| "Think step by step", "be thorough" | Effort does this | Set the effort |
| "Show your reasoning" | Can trigger a refusal | Ask for the evidence or the decision |
| "Don't be lazy", "don't stop early" | Written for older models; causes overwork | A definition of done it can run |
| "Always use subagents", "minimise tool calls" | Wrong as often as right | Let it choose |
| "Reply in under N words", "be concise" everywhere | Cuts what you needed | Say what the answer is for |
| "Update me every N steps" | Already does | Delete |
| "Avoid a generic AI look" | Nothing to act on | Name the patterns to avoid |
| Folder trees, dependency versions, history | Stale, and readable from the repo | Delete |
| "Ask before doing anything" | Constant interruptions | List the few actions that need approval |

`/doctor prompt-audit [path]` finds many of these for you.

## Sources

- [Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)
- [Prompting Claude Sonnet 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-6)
- [Models overview](https://platform.claude.com/docs/en/models/overview)
- [Model configuration in Claude Code](https://code.claude.com/docs/en/model-config)
