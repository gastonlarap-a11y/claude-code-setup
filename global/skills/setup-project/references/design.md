# Step 3 — design detail

Read at step 3 of `SKILL.md`, before composing the target config.

## Standard skill set (forward-looking, not just observed)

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

## Architecture principles (selective, auditable)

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

## Command runner (canonical per stack)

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

## Plugins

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

## Monorepo

Root CLAUDE.md only orients (package list + where commands run); each actively
developed package gets its own short `CLAUDE.md` and, if it has its own procedures,
`.claude/skills/`; suggest `claudeMdExcludes` in `.claude/settings.local.json` for areas the
user never touches.

## Environment interview (one variable at a time)

When required variables lack local values, interview the user — one question per variable
(what it is for, expected format, an example), never batched and never guessed. Then write
the answers yourself into the file the repo's convention dictates (`.env`, `.env.local`,
`secrets.env`, …) AFTER verifying that file is gitignored — if it is not, fix `.gitignore`
first. Create or update `.env.example` with placeholders only. Real values never appear in
CLAUDE.md, settings, committed files, or the step-4 proposal. This is the one deliberate
exception to the batched-questions rule below.

## Ask before proposing (batched, one message)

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
