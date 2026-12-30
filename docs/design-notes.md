# Why the template is the way it is

Each decision, what supports it, and what would change it. Sources read, and behaviour
checked with Claude Code 2.1.357, on 2026-12-29.

**[tested]** means we also ran it ourselves.

## Instructions

**Short, and written by a person.** A study of repository context files found that
LLM-written ones slightly lowered task success (0.5–2%) while raising cost by 20–23%.
Developer-written ones helped by 2.4%, not statistically significant, at up to 19% more
cost ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)). So there is no generator,
and `check-config.sh` prints what the fixed context costs. Another study of 1,650
sessions found no detectable effect of file size or position
([arXiv 2605.10039](https://arxiv.org/abs/2605.10039)): brevity is about cost and
upkeep, not a guaranteed gain in quality.

**Commands, traps and off-repo decisions; no architecture tour.**
[Best practices](https://code.claude.com/docs/en/best-practices) says to leave out what
Claude can learn from the code.

**Under 200 lines per file; imports only for what every session needs.** Imports load in
full ([memory](https://code.claude.com/docs/en/memory)). Design, API and CI rules are
path-scoped instead.

**Guide comments stay in the files.** Claude Code strips HTML comments. **[tested]**

**Preferences in `~/.claude/CLAUDE.md`, not in seeded memories.** Auto memory belongs to
Claude, seeding it by hand isn't documented, and it isn't treated as strict instructions.

**`# Compact instructions`** is a documented section that steers what survives compaction
([costs](https://code.claude.com/docs/en/costs)).

## Enforcement

**One `verify.sh` for people, CI and the hook.** Giving Claude a check it can run is the
first recommendation in best practices. With the hook, Haiku 5.5 finished in green 3
times out of 3; without the template, 0 out of 3. **[tested]** That is one small case, not
a benchmark.

**The Stop hook insists once.** Claude Code would allow several rounds, but a check that
fails for reasons outside the change would trap the session. After one try it tells you.

**It compares content, not `git status`.** Otherwise it would blame Claude for work you
had in progress, or miss changes it committed.

**The secrets guard is separate from `deny`.** `deny` covers the file tools and the
commands Claude Code recognises; `python -c` isn't one of them. The guard stopped it.
**[tested]** Neither is a security boundary: a script that opens the file gets through. The
[sandbox](https://code.claude.com/docs/en/sandboxing) stops that too. **[tested, macOS]**

**The guard splits commands into words instead of matching text.** The first version was a
set of regular expressions. In review it missed `grep "A|B" .env` and blocked
`git ls-files | grep .env`. A guard that interrupts normal work gets switched off, so half
of its tests are commands that must pass.

**`env-names.sh` replaces a `sed` one-liner.** The first version of this template
suggested `sed 's/=.*/=<valor>/'` to hide values. It leaks every line after the first of
a multi-line value, such as a private key. **[tested]** If you used it on a file with one,
rotate that key.

## Workflow

**Specs are one page and optional.** They let a clean session pick up the work.
Anthropic's posts on [long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
rely on the same thing: a written list of checkable outcomes, and progress notes. Heavier
frameworks add a lot of Markdown to review
([Böckeler on spec tools](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)).

**`/nuevo-proyecto` is a thin link.** The steps live in one guide, and the skill points to
it. It's a symlink, so there's no installed copy to go stale. It never starts by itself,
because it creates files, and a script rather than the model decides which case applies. In
our first version Claude ran that script itself and was sometimes refused permission; now
Claude Code runs it when you invoke the skill. **[tested]**

**The reviewer never saw the work being done.** A separate evaluator judges better than
the author ([harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)).
It reports against the criteria and skips style, so it doesn't invent work. On a change with
two planted faults, a missed criterion and an out-of-scope edit, it reported both.
**[tested]**

**Evals are graded by scripts.** Cheaper and repeatable
([demystifying evals](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)).
`--compare` exists because a case that passes without the config proves nothing about it.
Our first sample case was exactly that, and was replaced.

## Would change our mind

| If… | then |
|---|---|
| You maintain this across a team or many repos | Package `.claude/` as a plugin, for versioning and `claude plugin eval` |
| `verify.sh` can't run in under two minutes | Keep the hook to lint and types; leave tests to CI |
| Your toolchain works in the sandbox | Turn it on and commit it |
| Claude Code starts reading `AGENTS.md` next to `CLAUDE.md` by default | Drop the `@AGENTS.md` line |
