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

Grade every existing instruction against this checklist. Each finding becomes
keep / tighten / move / add / retire — retire is always shown to the user, never silent.

- **Accuracy**: documented commands actually pass; named paths/modules exist; versions match
  the lockfiles.
- **Budget**: the root instruction file — CLAUDE.md plus any @-imported AGENTS.md — stays
  ≤ ~60 lines for a typical repo (hard cap 150; official guidance
  is < 200). Only always-true, always-needed facts: what the project is (one line), verified
  commands, hard do/don'ts, and locations an agent could not find by searching. Directory
  maps and stack overviews are derivable — 2026 studies found them unhelpful and `/doctor`
  trims them. Litmus test per line: *would removing it cause Claude
  to make mistakes? If not, cut it.* Include only the official best-practices categories:
  non-guessable commands, non-default style rules, testing instructions, repo etiquette,
  env quirks, architectural decisions. Never include: what reading the code already shows,
  standard conventions of the language, or information that changes frequently.
- **Placement** — the core efficiency move; wrong placement is what wastes tokens:
  - language/area-specific guidance → `.claude/rules/<topic>.md` with `paths:` globs
    (loads only when touching matching files);
  - multi-step procedures (release, migration, scaffolding, deploy) →
    `.claude/skills/<name>/SKILL.md` (loads on demand; `disable-model-invocation: true`
    for side-effectful ones);
  - guarantees ("never edit X", "always format") → `permissions.deny` or hooks, not prose;
  - reference material → skill `references/*.md`, loaded only when the topic comes up.
- **Duplication/conflicts**: nothing the code, README or manifests already state; no rule
  repeated across files; no contradictions (Claude resolves them arbitrarily — fix them).
  Scope of the comparison: files *in the repo*. Overlap with the user's `~/.claude/CLAUDE.md`
  is never a reason to cut anything from `AGENTS.md` — that file is read by Codex, Antigravity
  and Cursor, none of which load Claude's global memory.
- **Other-tool configs**: `AGENTS.md` present → root CLAUDE.md becomes `@AGENTS.md` import
  plus Claude-specific deltas below it (one shared source for all agents). Claude Code reads a
  bare `AGENTS.md` natively (≥ 2.1.277), but only while no `CLAUDE.md`/`CLAUDE.local.md`
  exists on the path — the gitignored `CLAUDE.local.md` from the baseline would silently turn
  that off — so the explicit import stays: it works on every surface and never loads twice.
  Maintainer-only notes go in `<!-- -->` comments, which are stripped before loading. `.cursorrules`
  & co. → merge their still-true content into the shared files; leave the originals alone
  (`/init` with `CLAUDE_CODE_NEW_INIT=1` also reads AGENTS.md/Windsurf/Cline/Devin rules
  natively — this protocol supersedes it, but mention it for quick bootstraps).
  `GEMINI.md` present → same merge into the shared file; it is legacy (Gemini CLI retired
  2026-06-18) and its successor Antigravity CLI reads `AGENTS.md` natively, so leave the
  file alone and generate no `.gemini/` bridge.
- **Coverage gaps**: missing test/lint/build commands, no architecture map, routine commands
  not pre-approved in permissions, secrets not deny-listed, generated/vendored dirs not
  read-blocked.
- **Provenance**: every rule file carries the `<!-- origin · review-by -->` line from the
  rules skeleton. Missing it, or past its date → re-test: drop the rule, run a task it
  governs, and retire it if the model complies without it (stale rules are the largest
  failure class in 2026 rule studies; models also outgrow rules written for older ones).
  New rules are proposed only for an observed failure or a correction repeated twice.
- **Skills coverage**: `.claude/skills/` covers the step-3 standard skill set where
  applicable (scaffold / verify / deploy / db-migration). A CLAUDE.md that references
  `.claude/skills/` while the directory is missing or empty is a gap, not a valid state.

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
| `.claude/skills/<name>/` | the standard skill set below + repeated procedures found in step 1, as done HERE | on demand |
| Hooks | only for guarantees with a deterministic tool behind them (e.g. formatter configured) | zero context |
| `CLAUDE.local.md`, `.claude/settings.local.json` | personal-only bits found in the audit; must be gitignored | — |
| `docs/exec-plans/` + AGENTS.md `## Plans` | only when step 1 shows multi-session work (migration, large feature): checked-in plan with progress log, the handoff between sessions | not context-loaded |

### Standard skill set (forward-looking, not just observed)

Evaluate all four for every project; create each one when its basis exists in the repo or
its roadmap docs, discard with a one-line reason when it does not. Skeletons in
`references/templates.md`:

- `new-<unit>` — scaffold the repo's repeating unit of work (module/slice/feature/package),
  derived from the best existing exemplar; mandatory when roadmap docs show more units
  coming.
- `verify` — launch the app and prove a change works end-to-end (dev command, health
  URL, expected output); the global run/verify skills look for this first. Libraries get a
  test-based variant.
- `deploy` / `release` — when a deploy/release procedure is documented or detectable (CI
  deploy job, Dockerfile, launchd/systemd, store publishing); always
  `disable-model-invocation: true`. In the roadmap but not built yet → batched question.
- `db-migration` — when a migrations tool exists: create/apply/regenerate client, dev vs
  prod.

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

### Architecture principles (selective, auditable)

Run the selection protocol in the `architecture` skill's `references/principles-catalog.md`
(`~/.claude/skills/architecture/…` once installed, `global/skills/architecture/…` in the
claude-code-setup repo — the skill is manual-only, so read the file directly) against the
step-1 classification: grade each candidate principle `adopt` (code already
follows it → verifiable repo rule) / `propose` (high-value gap, user decides) / `discard`
(one-line reason). Any subset is valid, including none. Every kept principle is rewritten
naming this repo's real directories/modules — never a bare principle name. Destination:
`## Architecture` block in root CLAUDE.md (3–6 bullets, inside the budget) or a
`paths:`-scoped `.claude/rules/architecture.md`; where the catalog lists an enforcement tool
for the stack, offer the executable rule too. `ARCHITECTURE.md` (skeleton in
`references/templates.md`) is offered ONLY when non-obvious structural decisions need their
why recorded — never created without step-4 approval.

Creating or configuring a project ALWAYS produces or updates `README.md` (skeleton in
`references/templates.md`; drop speculative sections). Existing README: fill gaps and fix
commands proven wrong in step 1 — never delete or rewrite the user's prose; every change
appears in the step-4 proposal. Language: match the existing docs; brand-new projects
default to English unless the user chooses otherwise ("Ask before proposing"). README
`Commands` and CLAUDE.md `## Commands` mirror the runner entries — one source of truth.

### Command runner (canonical per stack)

| Stack | Runner | Standard entries |
|---|---|---|
| Node family (NestJS/Next.js/RN/TS) | `package.json` scripts | `dev` `build` `test` `test:e2e` `lint` `typecheck` |
| Go | `Makefile` | `run` `build` `test` `lint` `generate` |
| .NET | `dotnet` CLI verbs (native — don't wrap); compound workflows (migrations, infra-up, seed) → `Makefile` or `scripts/*.ps1` (ask) | — |
| Android | Gradle tasks (already native) | — |
| Flutter | `Makefile` (single app) / melos scripts (when `melos.yaml` exists) | `run` `test` `analyze` `build` `gen` |

When verified commands are scattered (CI-only, docs-only, raw multi-flag invocations) or
missing standard names, propose consolidating them into the runner (step-4 approval):
reuse existing names, add missing ones, never rename ones that work.

Nothing is enabled in the user's global settings — deliberately, not by omission: a plugin
loaded where it does not apply is pure context cost. Every plugin a project needs, including
the language's LSP, is enabled in that project's own `.claude/settings.json`.

Plugin mapping when `dev-plugins` is registered: NestJS → `nestjs` + `api-design` ·
Go service → `go` · Android → `android-kotlin` · Next.js → `react-nextjs` · Flutter →
`flutter` · React Native → `react-native` + `expo@claude-plugins-official` · C#/.NET →
`dotnet` + `api-design` · add `bots` /
`realtime` / `background-jobs` per domain · any project with a user-facing UI (web or
mobile, any framework) → `ux` · a datastore the repo owns (schema, migrations, ORM) →
`databases` · `Dockerfile` / compose / K8s manifests in the repo → `docker-kubernetes`.
The official code-intelligence (LSP) plugin for the project's language goes through the
compatibility-checked batched question below. Plugins synced from claude.ai stay off at user
scope (`"<name>@synced": false`); a project whose stack matches one (e.g. CockroachDB →
`cockroachdb@synced`, Auth0 → `auth0@synced`) sets it `true` in its own `.claude/settings.json`.

Third-party additions (skills, plugins, MCP servers) follow a two-tier rule:
official/curated marketplaces install after the compatibility check; community/unvetted
sources require the checklist in templates § Third-party due diligence first — never
auto-install from an unvetted source.

Stack without a matching plugin, or no marketplace available: encode the equivalent
essentials as local `.claude/rules/` + `.claude/skills/` instead — derived from this
project's code first, completed via the `research` skill (or official docs) only for gaps.
Project skills in `.claude/skills/` load on their own, no marketplace needed (CLI ≥ 2.1.157).
The result must be self-sufficient: the project's config cannot depend on files that exist
only on one person's machine.

Monorepo: root CLAUDE.md only orients (package list + where commands run); each actively
developed package gets its own short `CLAUDE.md` and, if it has its own procedures,
`.claude/skills/`; suggest `claudeMdExcludes` in `.claude/settings.local.json` for areas the
user never touches.

New/empty project: interview the user first — one question at a time, START.md style —
following `references/new-project-interview.md`; its answers stand in for the missing code
evidence and pre-fill the batched questions below (never re-ask what it settled). Existing
projects skip it: code evidence outranks questions. Conventions come from the chosen stack's
plugin or the user's template repo, and the config states the intended architecture so the
very first sessions build it consistently.

### Environment interview (one variable at a time)

When required variables lack local values, interview the user — one question per variable
(what it is for, expected format, an example), never batched and never guessed. Then write
the answers yourself into the file the repo's convention dictates (`.env`, `.env.local`,
`secrets.env`, …) AFTER verifying that file is gitignored — if it is not, fix `.gitignore`
first. Create or update `.env.example` with placeholders only. Real values never appear in
CLAUDE.md, settings, committed files, or the step-4 proposal. This is the one deliberate
exception to the batched-questions rule below.

### Ask before proposing (batched, one message)

Only questions detection cannot answer — skip any the repo already answers or the
new-project interview already settled:
- Backend HTTP service without OpenAPI → offer OpenAPI/Swagger. If accepted, configure it
  fully per the stack plugin (nestjs `api-conventions` · dotnet `architecture` · go
  `tooling`); record the docs URL in the README and spec-generation in the runner.
- **No CI workflow detected** (new or legacy project) → ALWAYS ask whether to add one
  (built per the `ci-cd` skill). Never create CI without an explicit yes; if CI already
  exists, do not offer.
- Deployment target not detectable → README `Deployment` section.
- Formatter configured (Biome, Prettier, gofmt, ktlint, …) → ALWAYS offer the PostToolUse
  format hook (templates.md skeleton), noting its cost: one process spawn per edit.
- A typecheck or lint command that runs in seconds and passes TODAY → ALWAYS offer the
  end-of-turn gate (templates § End-of-turn gate). It is the only sensor that checks the work
  instead of the config; without it, "verify before declaring done" rests on the model
  remembering. Never wire it onto a check that is currently failing.
- Official code-intelligence (LSP) plugin exists for the language → offer it AFTER checking
  the toolchain supports it (required binary present or installable; compatibility notes in
  templates.md — e.g. typescript-lsp needs tsserver, absent under tsgo).
- Deploy procedure in the roadmap but not built yet → create the deploy skill now marked
  "pending validation", or defer until it exists.
- ALWAYS ask: which other agent CLIs does the team use for this project — Codex CLI,
  Antigravity CLI, or none? Signs in the repo (`.codex/`, `.agents/`) only pre-fill the
  suggested answer. Per selection, generate the bridges from templates § Other-agent
  bridges: both get the `.agents/skills` symlink (their shared standard location); Codex
  also gets `.codex/config.toml` (+ `.codex/hooks.json` only when mirroring a guarantee
  generated for Claude Code in this same session). Antigravity needs nothing beyond the
  symlink — it reads `AGENTS.md` natively. Never generate without the explicit choice.
- GitHub remote and no `github` MCP server registered → offer the official GitHub MCP
  (tool search defers schemas, so its idle context cost is near zero).
- Browser-testable UI (Next.js / React Native / Flutter web) →
  offer `playwright@claude-plugins-official`. Auth/payments/PII surface → offer
  `security-guidance@claude-plugins-official`.
- Step-1 found COMMITTED search noise → offer a root `.ignore` listing those globs
  (templates § Search-noise ignore). `permissions.deny` blocks `Read`, not `Grep`, and
  `.gitignore` by definition does not cover committed files — so without it every search keeps
  hitting them. Never offer it for gitignored build output: ripgrep already skips that.
- Brand-new project → README language.
- .NET only → unix-first (`Makefile`) or Windows-first (`scripts/*.ps1`) team.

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
