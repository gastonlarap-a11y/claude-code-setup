---
name: setup-project
description: Create, audit or improve a project's agent configuration — AGENTS.md/CLAUDE.md, README, .claude/ rules, skills, settings, plugins — fitted to its real stack. Use when a project has no AI config, when asked to set up, review or improve it, or when drift shows up (a documented command fails, a convention contradicts the code).
argument-hint: "[optional focus: audit | a subdirectory | a concern like 'testing']"
---

# Project configuration protocol

Goal: after this runs, every session in this project starts with maximum real context at
minimum token cost, and the config keeps itself current (step 6). The project's own code is
the source of truth: derive conventions from what exists; never impose foreign style on an
established codebase.

Scope/focus: $ARGUMENTS (empty = full pass on the current project).

Hard rules:
- **Preserve intent.** Never silently delete or rewrite existing instructions (CLAUDE.md,
  AGENTS.md, .cursorrules, …). Reorganize, dedupe and tighten — and list every dropped or
  changed line in the step-4 proposal.
- **Verify, don't trust.** Every command you document must have been run by you here (or
  copied verbatim from CI). Every path you mention must exist.
- **Ask when signals conflict** (two package managers, mixed test runners, docs that
  contradict code): ask the user; never pick silently. Also ask the step-3 proactive
  questions — batched, once.
- **Nothing is written before the step-4 proposal is approved.**
- Config files in English. Conversation and report in the user's language.

## 1. Discover (read-only)

- **Stack**: manifests (`package.json`, `go.mod`, `pubspec.yaml`, `build.gradle(.kts)`,
  `settings.gradle*`, `Cargo.toml`, `pyproject.toml`, `requirements.txt`, `composer.json`,
  `*.csproj`, `Gemfile`, `pom.xml`, `mix.exs`, …), frameworks, entry points; package manager
  from lockfiles; language/tool versions from configs.
- **Shape**: monorepo markers (`pnpm-workspace.yaml`, `workspaces`, `turbo.json`, `nx.json`,
  `go.work`, `melos.yaml`, Gradle `include`s) and their packages; approximate size
  (`git ls-files | wc -l`); generated/vendored directories; and COMMITTED search noise —
  minified bundles, `__snapshots__`, large JSON/CSV fixtures, generated API clients. Gitignored
  build output needs nothing (ripgrep already skips it); committed noise is what leaks.
- **Commands** (run each one; broken ones are flagged here and fixed via the step-4
  proposal, or discarded): test, lint,
  typecheck/analyze, format, build, dev/run, migrations, codegen. Sources: manifest scripts,
  Makefile/Taskfile/justfile, CI workflows.
- **Conventions**: sample 2–3 recently-active feature areas (`git log --stat`) and record
  observed patterns: layout, naming, error handling, test placement/style, DI, state
  management. In legacy projects these observations OUTRANK generic best practices.
- **Architecture**: classify the project type(s) (api-service, ui-web, mobile-app,
  library-sdk, cli, worker-pipeline, monorepo-mixed) and record the structure already
  present: top-level areas, import/dependency direction, where domain logic vs transport/IO
  lives. Feeds the step-3 principle selection.
- **Existing AI config** (full inventory): `CLAUDE.md`, `CLAUDE.local.md`, `.claude/**`
  (settings, rules, skills, hooks, agents, commands), `AGENTS.md` (+ nested ones and
  `AGENTS.override.md`), `.agents/skills/`, `GEMINI.md`, `.gemini/` (settings, commands,
  skills), `.codex/` (config.toml, hooks.json, agents, skills), `.cursorrules`,
  `.cursor/rules/`, `.windsurfrules`, `.windsurf/rules/`, `.clinerules`, `.devin/rules/`,
  `.github/copilot-instructions.md`, `.mcp.json`, nested `CLAUDE.md` files in subdirectories.
- **Ecosystem**: `claude plugin marketplace list` (is `dev-plugins` or another relevant
  marketplace registered?), `claude plugin list` — including its "Synced from claude.ai"
  section (`<name>@synced`: plugins the user's claude.ai account pushes into every session) —
  and `claude mcp list`.
- **Docs**: README/ARCHITECTURE/CONTRIBUTING — read them; config points to them, never
  duplicates them into CLAUDE.md. Diff the README against the skeleton in
  `references/templates.md`: missing sections and commands proven wrong become step-3 work.
  Also read roadmap/plan docs (`PLAN.md`, `TODO*`, implementation guides under `docs/`):
  procedures the project is GOING to repeat feed the step-3 standard skill set.
- **Env vars**: required variables from `.env.example`, the repo's env-reader (the config
  file that reads the environment), CI `env:` blocks, compose/manifests — note which ones
  lack local values. Never read the values in existing `.env`/secrets files, only the
  variable names. Feeds the step-3 environment interview.

## 2. Audit the existing config (skip when there is none)

Read `references/audit.md` now and grade every existing instruction against its checklist
(accuracy, budget, placement, duplication, other-tool configs, coverage gaps, provenance,
skills coverage). Each finding becomes keep / tighten / move / add / retire — retire is
always shown to the user, never silent. Key rule carried into step 3: `AGENTS.md` present →
root CLAUDE.md becomes `@AGENTS.md` import plus Claude-only deltas.

## 3. Design the target config

Compose only from what the project actually needs — a missing section beats a speculative
one. Skeletons for every block: `references/templates.md` (read it before writing files).

Universal baseline — applied to every project, no analysis or question needed: permissions
`deny` for secrets and generated/vendored reads (paired with gitleaks in CI when a
workflow exists — see the `ci-cd` skill; deny rules alone are advisory), `ask` for
pushes/migrations, gitignored local config (`CLAUDE.local.md`,
`.claude/settings.local.json`), the step-6 maintenance block, the engineering-standards
block, and an accurate README. Everything else below is
derived from the repo's own evidence.

| Block | Contents | Budget |
|---|---|---|
| `AGENTS.md` (root, canonical) | identity, verified commands, non-derivable rules, non-obvious locations (optional), engineering standards | ≤ ~60 lines |
| `CLAUDE.md` (root, thin) | `@AGENTS.md` import, Claude-only deltas, maintenance block | ≤ ~10 lines |
| `README.md` | human usage docs: always created for new projects, non-destructively updated for existing ones | not context-loaded — thorough beats terse |
| `.claude/rules/<topic>.md` | per-language/area conventions derived from observed code, `paths:`-scoped | ≤ ~40 lines each |
| `.claude/settings.json` | `enabledPlugins`, `permissions.allow` for the verified routine commands, `permissions.deny` for secrets + generated/vendored reads | — |
| `.claude/skills/<name>/` | the standard skill set (`references/design.md`) + repeated procedures found in step 1, as done HERE | on demand |
| Hooks | only for guarantees with a deterministic tool behind them (e.g. formatter configured) | zero context |
| `CLAUDE.local.md`, `.claude/settings.local.json` | personal-only bits found in the audit; must be gitignored | — |
| `docs/exec-plans/` + AGENTS.md `## Plans` | only when step 1 shows multi-session work (migration, large feature): checked-in plan with progress log, the handoff between sessions | not context-loaded |

Read `references/design.md` now — it holds the rest of this step: the standard skill set
(`new-<unit>` / `verify` / `deploy` / `db-migration`, each created or discarded with a
reason), architecture-principle selection, the canonical command runner per stack, plugin
mapping and third-party rules, monorepo layout, the one-variable-at-a-time environment
interview, and the batched questions to ask before proposing.

Harness-dependent blocks (hooks schema, skills frontmatter, rules `paths:` scoping, plugin
names) are verified against the current official Claude Code docs via the `research` skill
before writing — never from memory; `references/templates.md` is the starting point, not
the authority.

Canonical file: with no existing instruction file, generate `AGENTS.md` (the cross-agent
standard, stewarded by the Linux Foundation — Codex, Cursor and Antigravity read it
natively) plus the thin `CLAUDE.md` that imports
it. A project that already has CLAUDE.md-only keeps CLAUDE.md canonical (full content, as
before) — offer the AGENTS.md split as optional in step 4, never forced. `AGENTS.md` already
present → the step-2 rule applies (import + deltas).

The canonical instruction file (AGENTS.md for fresh configs, CLAUDE.md otherwise) always
includes the engineering-standards block from `references/templates.md`,
minus lines this repo's own config files already cover (never counting anyone's `~/.claude`).

Creating or configuring a project ALWAYS produces or updates `README.md` (skeleton in
`references/templates.md`; drop speculative sections). Existing README: fill gaps and fix
commands proven wrong in step 1 — never delete or rewrite the user's prose; every change
appears in the step-4 proposal. Language: match the existing docs; brand-new projects
default to English unless the user chooses otherwise (design.md § Ask before proposing). README
`Commands` and CLAUDE.md `## Commands` mirror the runner entries — one source of truth.

New/empty project: interview the user first — one question at a time, START.md style —
following `references/new-project-interview.md`; its answers stand in for the missing code
evidence and pre-fill the batched questions in `references/design.md` (never re-ask what it
settled). Existing
projects skip it: code evidence outranks questions. Conventions come from the chosen stack's
plugin or the user's template repo, and the config states the intended architecture so the
very first sessions build it consistently.

## 4. Propose, then apply

Present one compact plan: per file — create / keep / tighten / move / retire, each with a
one-line reason, plus before/after line counts of always-loaded content (that difference is
the per-session token cost). Score the closing `Confianza:` line with
`references/confidence-rubric.md` — read it here, since a config proposal always mixes
executed commands with inferred conventions. Include the architecture-principle selection as its own list:
adopted / proposed / discarded, one-line reason each — the user edits this selection before
anything is written. Get approval; adjust if redirected. Then write exactly what was
approved.

## 5. Verify

- Re-run every documented command; every mentioned path exists.
- README commands match the runner entries and each one ran in step 1; every README path
  and link exists.
- The engineering-standards block is present in the generated canonical file (AGENTS.md or
  CLAUDE.md).
- Each documented architecture principle spot-checks true against the code today; if an
  enforcement rule was approved, its command runs and passes.
- `wc -l` per file within budget; report total always-loaded lines (CLAUDE.md + imported
  AGENTS.md + unscoped rules) before vs after.
- `.gitignore` covers `CLAUDE.local.md`, `.claude/settings.local.json` and secret files.
- Bridges, if generated: the `.agents/skills` symlink resolves, and
  `.codex/config.toml` / `.codex/hooks.json` parse cleanly.
- `/doctor` reports no configuration issues for the project.
- Tell the user to open a fresh session and check `/context` (real cost) and that routine
  commands no longer prompt for permission, then run `/doctor prompt-audit` (stale paths or
  commands, contradicting files, patterns written for older models). After a few days,
  `/skill-doctor` lists each skill's listing cost and use count, and `claude plugin details
  <name>` a plugin's always-on cost — retire what goes unused. Measured on CLI 2.1.284 (not
  documented): skills and upfront tool schemas share one startup floor, so pruning buys
  relevance and untruncated descriptions rather than a smaller `/context` total.
- Suggest the commit (Conventional Commits style, e.g. `chore: add claude code project
  config`); do not commit unless asked.

## 6. Leave it self-improving

Append this maintenance block to the project CLAUDE.md (verbatim — it is the improvement
loop that keeps the config honest between runs):

```markdown
## Config maintenance
- After ANY task that changed structure, commands or conventions: check that this file — and
  AGENTS.md if present — still matches reality; propose the exact edit in the same session.
- Same-session fix also when a documented command fails, a stated convention contradicts the
  code, or the user corrects the same thing twice.
- New repeated procedure → propose a `.claude/skills/` entry; new language/area convention →
  a `paths:`-scoped rule in `.claude/rules/` — never more always-loaded lines.
- New technology appears in the repo (dependency, SDK, platform, infra — e.g. a cloud
  provider or a new datastore) → offer the matching plugins/skills/rules in the same
  session; ask first, never add silently.
- After structural changes (new package, framework migration, tooling swap), re-run
  `/setup-project audit`.
```

Auto memory (machine-local) accumulates personal learnings on its own; during re-audits,
promote anything team-relevant from it into the shared CLAUDE.md/rules.

Optional, offer but do NOT install by default: a `Stop` hook that reviews the session
transcript when a turn ends and proposes CLAUDE.md/rules updates (official pattern from the
large-codebases guide). Warn about its cost — it runs on EVERY turn end; the prose
maintenance block above is the recommended default.

Re-running this skill on an already-configured project = re-audit: diff steps 1–2 against
reality and propose only the delta — including architectural drift: documented principles
the code no longer follows are re-graded (re-adopt, amend, or retire), never left stale.
The re-audit also refreshes the project's maintenance block to the current version above.

## 7. Report

In the user's language: files created/changed with line counts (naming which file is
canonical — AGENTS.md or CLAUDE.md), README created/updated
(which sections), what was preserved from the pre-existing config, plugins enabled,
other-agent bridges generated (if any), each verified command with its real result, and
the always-loaded context total vs before.
