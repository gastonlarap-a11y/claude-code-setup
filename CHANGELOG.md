# Changelog

Repo-level changes: installers, `global/` config, CI, protocols and cross-marketplace
behavior. Individual plugins keep their own `version` in
`plugins/<name>/.claude-plugin/plugin.json` (dual-bump rule); they appear here only when
a change affects the marketplace as a whole.

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) · dates YYYY-MM-DD.

## [Unreleased]

### Changed
- Default session model `opus` → `sonnet` and `effortLevel` `high` → `medium` (`fallbackModel`
  `sonnet` → `opus`, since a fallback equal to the primary did nothing). The official cost guide:
  Sonnet handles most coding and costs less, Opus is for complex architecture, and thinking bills
  as output tokens — on a Pro plan this default was the largest drain on the usage limit. Opus
  stays one `/model opus` (or `opusplan`) away.
- `setup-project` audit (`references/audit.md` § Placement) gains the split-by-area pattern for
  oversized AGENTS.md files: rules move verbatim to `paths:`-scoped `.claude/rules/`, AGENTS.md
  keeps the invariants plus a glob → rule table for other agents, and a line-by-line check
  proves nothing was lost. Applied on 2026-12-02 to four repos: always-loaded instructions
  ~33k → ~9.4k tokens per session (manga-tracker-api alone 13.4k → 3.3k).

### Added
- `/harness --guards [days]` counts real guard denials per guard in Claude Code transcripts
  (only `tool_result`s that start with the hook-error prefix — quoting a guard's text does not
  count): the evidence a ledger re-test needs. Skill usage is left to the built-in
  `/skill-doctor`. First run on the owner's Mac: 9 `guard-shell-edit` and 2
  `guard-git-add-all` denials in 30 days.
- README documents an optional weekly `/schedule` cloud routine that runs the checks, reports
  ledger entries past due and audits the repo's own config — report-only, never publishing.
- `HARNESS-LEDGER.md` + `scripts/check-ledger.sh` (CI + `verify` + Stop gate): every
  path-scoped rule and guard hook records the failure it answers, when to retire it and a
  `Review by` date. Missing entries and entries for deleted controls fail; past-due dates warn.
  Writing the ledger surfaced that all six global language rules were written up front, with
  no recorded failure — they are the first re-test candidates (the 2026-12-02 eval baseline
  already shows the bare model meeting some of the same conventions).
- `setup-project`: rule skeletons carry a token-free `<!-- origin · review-by -->` line and
  the audit re-tests rules that lack it or are past due; the engineering-standards block asks
  for an independent review (`/code-review` in Claude Code) on 3+-file changes; an optional
  `docs/exec-plans/` convention (+ AGENTS.md `## Plans`) gives multi-session work a
  checked-in handoff.
- Installers stamp `~/.claude/.harness-version` (release, commit, source checkout, time);
  `/harness` reports `Up to date`, `STALE: N commit(s) behind` or `version unknown`, so a
  machine that skipped a re-run is visible. Asserted by both smoke matrices.
- Guard hooks are tested for BEHAVIOR in both directions: `scripts/test-hooks.sh` (bash
  guards, Claude/Codex and Antigravity dialects) and `scripts/test-hooks.ps1` (the PowerShell
  ports, under Windows PowerShell 5.1 in `installer-smoke.yml`) run the shared cases in
  `scripts/fixtures/hook-cases.json` — what each guard must deny, what it must let through, and
  the fail-open contract (exit 0 + valid JSON on garbage input). Until now CI only linted them,
  and a guard that never fires looks exactly like one that works; breaking `git add .` detection
  on purpose now fails 4 cases. Wired into `validate.yml`, the `verify` skill and this repo's
  `verify-turn` Stop gate (2.4 s).
- `scripts/check-permission-rules.sh` (CI + `verify`): fails on any permission rule that mixes
  wildcards with the `:*` prefix form, the syntax that made the `DROP` deny rules match nothing.
- Behavioral evals for the five stack plugins (`plugins/{nestjs,go,android-kotlin,react-nextjs,flutter}/evals/`,
  two cases each): does the skill fire on natural phrasing, and does the plugin beat a
  no-plugin baseline? `scripts/run-plugin-evals.sh` wraps `claude plugin eval` and evaluates a
  temp copy without `defaultEnabled: false` — the eval sandbox honors that flag, so on the repo
  manifests the with-arm silently ran WITHOUT the plugin and every Δ read 0. Local only, on
  the Claude Code subscription login (consumes plan quota, never money): the script refuses to
  run while `ANTHROPIC_API_KEY` is set, since that would switch billing to API credits — and
  there is no CI workflow for it. First baseline (CLI 2.1.334, 1 run per arm): every skill fired on natural phrasing (10/10) and every with-plugin answer passed;
  Δ = 1 on 6 cases, Δ = 0 on 4 (`go/service-layout`, `android-kotlin/camera-permission`,
  `react-nextjs/product-page-data`, `flutter/orders-widget-test`) where the bare model already
  meets the conventions. Re-run on Sonnet (the subagent model), 3 runs per arm: still Δ = 0 —
  both arms passed every time (the one `flutter` with-arm miss was a Haiku-judge misgrade of a
  compliant answer). Those 4 cases are now trigger-only (`conventions.md` dropped; a lone
  with-only grader is scored, so their Δ = 1 now means "the skill fired"); the skill sections
  stay, since Codex/Antigravity and smaller models still read them. `flutter/orders-widget-test`
  also inlines the code under test: without it Sonnet declined to guess in both arms (0 vs 0).
- Every plugin manifest declares `repository` and `license` (MIT); all 14 plugins bumped a patch.
- `setup-project` detects COMMITTED search noise in step 1 (minified bundles, `__snapshots__`,
  large fixtures, generated clients) and offers a root `.ignore` for it. This closes a real gap
  rather than adding a knob: `permissions.deny` blocks `Read` but not `Grep`, and `.gitignore`
  by definition cannot cover committed files, so today those files surface in every search. Only
  offered on evidence — gitignored build output needs nothing, because ripgrep already skips it.
  Templates document why `.ignore` beats `.rgignore` (tool-agnostic) and that `.ripgrepignore`,
  which circulates in blog posts, is not a real filename.
- README: "Por qué aquí no hay RAG ni indexación del repo". Claude Code retrieves with agentic
  search over ripgrep, not embeddings — Anthropic tried RAG and dropped it. Written down so the
  recurring "should we index each project?" question has an answer with a reason attached, and
  so advice aimed at other tools (Aider's `CONVENTIONS.md`/`.aiderignore`, Cursor's deprecated
  `.cursorrules`) stops getting translated here one-to-one.
- `global/settings.json` governs plugins and skills synced from claude.ai, the second path into
  every session that the "nothing is enabled globally" rule did not cover. Measured on the owner's
  Mac (CLI 2.1.284, `claude -p "/context"` + `/skill-doctor`): `cockroachdb@synced`,
  `auth0@synced` and `cowork-plugin-management@synced` contributed 81 skills with 0 uses, 3 agents
  and 3 MCP servers failing to connect, and filled the skill listing to its 1% budget, truncating
  descriptions. They are now `false` at user scope (still live on claude.ai/Cowork; a project
  re-enables one in its own settings), and the 11 unused claude.ai skills are
  `skillOverrides: "name-only"`. Honest accounting: skills and upfront tool schemas share a
  ~17k startup floor, so the total stays ~17k — the listing drops 10k → 2.8k and relevant tool
  schemas take the space, with every own-skill description intact.
- `setup-project`: inventories the "Synced from claude.ai" plugins, maps them per project, and
  its verify step now points to `/skill-doctor`, `claude plugin details` and
  `/doctor prompt-audit` (≥ 2.1.283) instead of re-deriving that data by hand. Documents why the
  `@AGENTS.md` shim stays even though Claude Code reads `AGENTS.md` natively since 2.1.277 (a
  `CLAUDE.local.md` alone switches native reading off).

### Changed
- `setup-project/SKILL.md` 385 → 215 lines (~44% fewer tokens per invocation): the step-2
  audit checklist moved to `references/audit.md` (read only when config already exists) and
  the step-3 detail — standard skill set, architecture principles, command runner, plugin
  mapping, environment interview, batched questions — to `references/design.md`. Content
  moved verbatim; step numbers unchanged so cross-references hold.
- `harness` and `architecture` are `disable-model-invocation: true`: out of the skill listing,
  still `/harness` and `/architecture`. `/skill-doctor` showed 0 and 1 uses in 86 days, and the
  owner had already hidden both by hand — a machine-local override the installer would erase.
  `setup-project` reads the principles catalog by explicit path.
- `check-context-budget.sh` counts only model-invocable skills (frontmatter-scoped check) and
  drops its outdated premise that the CLI has no per-skill disable: 2590 → 1669 chars.
- AGENTS.md skeleton: `## Layout` becomes an optional `## Non-obvious locations`, deleted by
  default, and `## Rules` leads with non-derivable knowledge. 2026 studies (ETH Zürich, Princeton)
  found repository overviews unhelpful and only non-discoverable knowledge worth its tokens;
  `/doctor` trims directory maps too.
- Models by alias only: `model: "opus"` (Opus 5.5 has 1M natively, `[1m]` is redundant) and
  `fallbackModel: ["sonnet"]`, replacing IDs pinned to the previous generation.
  `attribution: false` (2.1.282) replaces the empty-string object and also hides the session URL.
- README: "Novedades" re-verified against CLI 2.1.284; the installer row warns that
  `settings.json` is copied wholesale (machine-local hooks, `effortLevel` and `/model` state are
  lost).
- `verify-turn` (`.sh` + `.ps1`) accepts `<globs>::<command>`: a command now declares the area it
  verifies and is skipped when the turn did not touch it. The gate was costing 11 s on **every**
  turn of a mixed .NET + web repo, including turns that edited nothing — a gate that expensive
  trains you to disable it. The `Stop` payload carries no file list, so the footprint is read off
  `git status --porcelain -z` (repo-root-relative, `*` crosses `/`). Backwards compatible: an
  argument with no `::`, or whose prefix contains whitespace (`--filter A::B`), always runs.
  A clean tree skips the scoped commands; when git cannot answer at all, everything runs.
- `permissions.defaultMode: "auto"` in `global/settings.json`. It belongs in the repo, not in
  `~/.claude/settings.json`: the installer copies that file wholesale, so a hand edit there is
  lost on the next run.
- `setup-project` no longer treats overlap with the user's `~/.claude/CLAUDE.md` as duplication
  to retire from `AGENTS.md`. A real audit proposed exactly that; `AGENTS.md` is the cross-agent
  canonical file and Codex, Antigravity and Cursor never load Claude's global memory.
- `databases` and `docker-kubernetes` moved from `global/skills/` to plugins (`databases@dev-plugins`,
  `docker-kubernetes@dev-plugins`, both `defaultEnabled: false`). A global skill puts its name and
  description in the system prompt of every session of every project even when never opened, and
  the CLI has no per-skill disable — so a skill that only some projects need belongs in a plugin,
  exactly as the repo's own "nothing is enabled globally" rule says. With shorter descriptions for
  `setup-project`, `architecture` and `harness`, the always-on cost drops 910 chars (~227 tokens
  per session, measured: 3500 → 2590).

### Added
- `check-context-budget.sh` now caps the combined length of the global skills' `description`
  fields (warn 2800 / fail 3200 chars). The 3500-char drift that prompted this was only found by
  a manual audit; the ceiling makes "stay global and stay short, or move to a plugin" a CI answer.

### Added
- `verify-turn` hook (`Stop`; `.sh` + `.ps1`): the end-of-turn quality gate. Every other guard
  here checks the config or the command — this one checks the **work**. It runs the project's
  own cheap checks as the turn closes and refuses to let it end if one fails, handing the
  failure back while the context is still alive. Until now "run lint/typecheck before declaring
  work done" was prose in `global/CLAUDE.md`: a guide the model had to remember, where a
  deterministic sensor belonged. Generic by design — each repo declares its own verified
  commands in `.claude/settings.json`. Handles the three known traps: `stop_hook_active` so a
  failure cannot loop, JSON `decision: block` (exit 1 is silently ignored by the harness), and a
  bounded `timeout`. Fail-open like the rest.
- `setup-project` now offers the gate for every project with a typecheck or lint that runs in
  seconds **and passes today** — wiring it onto an already-red check would block every turn from
  the start.

### Added
- `guard-shell-edit` hook (`PreToolUse`, Bash; `.sh` + `.ps1`): denies shell writes to source
  files inside the repo — `pathlib.write_text`, `open(…,'w')`, `sed -i`, `tee`, redirections
  into source extensions — and instructs the model to use Edit/Write. Generated and temp paths
  (`dist`, `build`, `bin`, `obj`, `node_modules`, `$TMPDIR`, `/tmp`) pass; fail-open.
  Motivated by a measured session where 229 of 932 Bash commands rewrote whole React/C# files
  through Python heredocs instead of Edit, against only 245 Edit calls.
- `scripts/check-context-budget.sh` + `validate.yml` step: hard ceiling on always-loaded
  instructions (`global/CLAUDE.md` ≤ 45 lines, warn at 40; each `global/rules/*.md` ≤ 40).
  Deterministic guard against Context Bloat, the smell found in 42% of real repos.
- `post-merge-cleanup` skill: the merge-verification + prune + fresh-branch procedure extracted
  out of the always-loaded `global/CLAUDE.md`.
- `references/confidence-rubric.md` for `setup-project`: how to score the `Confianza: NN%` line
  the global instructions now require, with per-cause deductions and calibration floors.
- `harness` skill + `show.sh`: a catalogue of everything the configuration provides — skills and
  what each is for, guards, per-language rules, plugins, and what carries over to other agents.
  Generated from the installed files rather than hand-written, so it cannot go stale; takes an
  optional term to filter. Runs standalone in any terminal, which is also how a local LLM or a
  non-Claude agent consumes it.
- `hooks/lib/agent-io.sh`: shared hook I/O so one guard script serves three CLIs. Claude Code
  and Codex share a contract field for field; Antigravity reads `.toolCall.args.CommandLine` and
  answers `{"decision": …}`. The dialect lives in this one file.
- `install.sh` registers the guards for Codex (`~/.codex/hooks.json`) and Antigravity
  (`~/.gemini/config/hooks.json`) — only when those config dirs already exist, merging with `jq`
  so hooks from other tools survive, and idempotent across re-runs.
- `github-new-repo` skill, rescued from `~/.claude/skills/` where it lived unversioned.

### Fixed
- `guard-shell-edit` (`.sh` + `.ps1`) denied commands that only READ a source file and
  redirected elsewhere (`jq … plugins/x/plugin.json > "$TMPDIR/…"`): with a redirect or `tee`
  as the write signal it now judges only the destination path, and a destination behind an
  unresolvable shell variable fails open (`$PWD`/`$CLAUDE_PROJECT_DIR` stay checked). Six new
  cases in `hook-cases.json` pin both directions.
- `AGENT-INSTALL.md` step 9 still said 17 plugins and 5 domain plugins — 19 and 7.
- Plugin counts in `README.md` and `AGENT-INSTALL.md` § Verify said 17 (12 personal) after
  `databases` and `docker-kubernetes` joined — 19 (14). The `new-plugin` skill now lists the
  discovery wiring no CI check covers: the `setup-project` plugin mapping and these counts.
- Own-repo agent config re-audited with `/setup-project audit`: `AGENTS.md` drops the partial
  CI-check enumeration (it omitted shellcheck, subagent model and context budget) for a pointer,
  and moves the plugin-secret mechanics into `new-plugin`; a `paths:`-scoped
  `.claude/rules/shell-scripts.md` records the script conventions (fail-open vs fail-loud,
  `.ps1` twins on PowerShell 5.1, `agent-io.sh` as the only dialect parser, SC2015); the repo
  wires its own `verify-turn` Stop gate from `${CLAUDE_PROJECT_DIR}` so it needs no install; and
  the dead `.gemini/settings.json` bridge is retired.
- The `DROP DATABASE` / `DROP TABLE` deny rules never blocked anything. `Bash(*DROP TABLE*:*)`
  mixes `*` with the trailing `:*` prefix syntax, so the CLI matches it as a literal prefix — only
  commands containing a literal `*` there — and has warned about it at every startup since
  2.1.282. Now `Bash(*DROP DATABASE*)` / `Bash(*DROP TABLE*)`, accepted without warning; no other
  rule in the repo has the pattern.
- `guard-git-push` and `guard-git-add-all` (`.sh` + `.ps1`) read past the end of the command
  line they were analysing. `sed 's/[;&|].*$//'` cuts per line, so in a multi-line command the
  segment bled into the following lines — `git push -u origin feat/x` followed by
  `gh pr create --base main` on the next line parsed `main` as a refspec and denied a perfectly
  legal push. Both now stop at the end of the line first. Verified with 8 cases: explicit
  pushes to main/master and bulk staging still denied, feature-branch pushes and multi-line
  commands allowed.
- `post-merge-cleanup` split `git branch -D` onto its own line, so a failed `git pull` — no
  network, a conflict, a wrong remote — still deleted the local branch and left the commits
  only on the remote. It happened in practice. The whole cleanup is now one `&&` chain, and the
  skill states that a successful `pull` is the second load-bearing condition alongside the
  merge verification, not a formality.
- Gemini CLI retired on 2026-06-18; its successor Antigravity CLI reads `AGENTS.md` natively and
  uses `.agents/skills/`. `setup-project` no longer offers or generates the `.gemini/settings.json`
  bridge (a legacy `GEMINI.md`/`.gemini/` found in a repo is still merged and left alone), and the
  other-agent question now asks about Codex and Antigravity.

### Changed
- `global/CLAUDE.md`: 44 → 36 lines while gaining three rules — tool-for-the-job (Read/Grep/Edit
  vs Bash), the scope contract for tasks touching 3+ files, and the confidence line. Removed
  what a deterministic mechanism already guarantees: the `git push`/force-push and secrets
  prose (covered by `guard-git-push.sh`, `guard-git-add-all.sh` and `permissions.deny`), the
  skill-routing bullets (covered by each skill's `description`), and the post-merge procedure
  (now a skill).
- `global/settings.json`: `Read`, `Edit`, `Write` and `MultiEdit` added to `permissions.allow`.
  Bash had 50 pre-approved entries and the editing tools none, which made the shell the cheapest
  path and produced the rewrite-by-heredoc pattern above. The `deny` list keeps precedence, so
  `.env*`, `secrets.env`, `.git/**`, lockfiles and keys stay protected.
- `format-on-edit` (`.sh` + `.ps1`): stop probing `dotnet csharpier` when it is not installed —
  it cost ~0.1 s per `.cs` edit and always failed on repos that format via `.editorconfig` +
  analyzers with `EnforceCodeStyleInBuild`.
- `setup-project` templates: the `new-<unit>` skeleton now settles the contract first, fans the
  independent branches out in parallel for units touching 6+ files, and keeps magnet files
  (DI registration, i18n dictionary, shared types, route tables) on the main thread.
- `install.ps1` wires the new hook to its PowerShell port on Windows without Git Bash.
- **Nothing is enabled globally any more**: the four official LSP plugins moved to `false` in
  `global/settings.json`, joining the 13 stack plugins. A language server loaded in a project of
  another language is pure context cost. Every plugin, LSP included, is enabled per project in
  its `.claude/settings.json`; `setup-project` maps stack → plugins and states this explicitly.
  The rule is now written down in `global/CLAUDE.md`, where it did not exist. `install.sh`
  re-applies the `enabledPlugins` block after installing, because `claude plugin install` turns
  a plugin on unless its manifest sets `defaultEnabled: false` — which the official LSP and
  expo plugins do not, so they silently came back on after every install.
- `global/settings.json` `model` → `opus[1m]`, matching what the machine actually runs, so a
  re-install stops reverting it.

## [1.0.0] - 2026-07-24

### Added
- Strict network allowlist for sandboxed commands (`sandbox.network.strictAllowlist`,
  CLI ≥ 2.1.219): egress limited to package registries (npm, Go proxy, pub.dev, Maven,
  NuGet) and GitHub; older CLIs ignore the key and fall back to permission prompts.
  Version floor in `START.md`/`AGENT-INSTALL.md` raised accordingly.
- `setup-project` discovery now also covers `.windsurf/rules/` and `.devin/rules/`, and
  notes `/init` + `CLAUDE_CODE_NEW_INIT=1` as the quick-bootstrap alternative it supersedes.
- `new-plugin` skill documents the marketplace `renames` map (safe plugin rename/retire,
  CLI ≥ 2.1.193).
- Own-repo agent config via `/setup-project` (dogfood): tracked `.claude/settings.json`
  (routine-command allows, secrets read-deny), `verify` and `new-plugin` project skills,
  engineering-standards block in `AGENTS.md`, config-maintenance block in `CLAUDE.md`,
  other-agent bridges (`.agents/skills`, `.gemini/settings.json`, `.codex/config.toml`)
  and local-config entries in `.gitignore`.
- Multi-agent bridges in `setup-project` (opt-in via batched question): shared
  `.agents/skills` symlink, `.gemini/settings.json` context bridge, project-scope
  `.codex/config.toml` / `.codex/hooks.json` skeletons (templates § Other-agent bridges),
  plus expanded discovery of other-agent config (`GEMINI.md`, `.gemini/`, `.codex/`,
  `.agents/skills/`, `AGENTS.override.md`, `.clinerules`).
- MCP/plugin offers by signal in `setup-project` (GitHub MCP, playwright,
  security-guidance) and a third-party due-diligence checklist (official vs community
  risk tiers).
- Global hooks: `guard-git-add-all.sh` (denies bulk staging), `audit-config-change.sh`
  (ConfigChange audit trail in `~/.claude/config-audit.log`), `notify-os.sh` (OS
  notifications, opt-in, unwired by default).
- Secret scanning in CI (`gitleaks/gitleaks-action@v3`) and in the `ci-cd` skill's
  conventions.
- CI gates: `check-plugin-version-bump.sh` (feature branches: a plugin change without its
  version bump fails) and `check-templates.sh` (setup-project skeletons must stay valid
  JSON/TOML, nested-fence aware).
- Installer preview flag: `install.sh --dry-run` / `install.ps1 -DryRun` (+ smoke run 6).
- Windows-native PowerShell ports of every hook and the statusline
  (`global/hooks/*.ps1`, `global/statusline.ps1`): same stdin/stdout JSON contract,
  fail-open, pure-ASCII sources (PS 5.1-safe). `install.ps1` wires them automatically
  when bash is absent (test override: `CLAUDE_FORCE_PS_HOOKS=1`); smoke run 8 exercises
  the rewrite and executes a port for real.
- `LICENSE` (MIT) and this `CHANGELOG.md`.

### Removed
- context7 MCP server (user decision: no freemium services in the config): the
  `research` skill and the `docs-researcher` agent now work exclusively against official
  docs on the web (WebSearch/WebFetch — previously the fallback). The data-driven
  MCP+secrets installer mechanism stays, empty, for future servers.

### Changed
- `fallbackModel` updated to `["claude-opus-5", "claude-sonnet-5"]` (Opus 5 is the Claude
  Code default since 2.1.219; `claude-opus-4-8` remains the Bedrock/Vertex lineage).
- Docs: README documents the primary model (`fable`) and the Claude 5 lineup, and the
  `global/rules/` row now lists `csharp`; `AGENTS.md` secrets note records that
  `${user_config.*}` is rejected in shell-form hooks (use exec form +
  `CLAUDE_PLUGIN_OPTION_<KEY>`, 2.1.207 security fix).
- `setup-project` now ALWAYS asks which agent CLIs to configure (Codex CLI / Gemini CLI /
  none) in the batched questions — repo signs only pre-fill the suggested answer; bridges
  still require the explicit per-agent choice.
- Repo root instructions split for dogfooding: canonical `AGENTS.md` + thin `CLAUDE.md`
  (`@AGENTS.md` import + Claude-specific delta).
- Installers: MCP secret injection is now data-driven from `global/mcp-servers.json` —
  adding a keyed server needs zero installer code.
- `global/settings.json`: deny `Edit(.git/**)` + dependency lockfiles; wired the
  guard-git-add-all and audit-config-change hooks.
- Docs accuracy: Gemini CLI does not read `AGENTS.md` natively (bridge documented);
  Gemini CLI individual-tier sunset noted (successor: Antigravity CLI); MCP tool-search
  novelty added; README sync snippet uses targeted staging (`git add global`).
- README: new "Comandos y skills disponibles" reference — every invokable command
  (manual/auto skills, plugin skills, installer flags, validation scripts, plugin flow)
  with what it does and when to use it; Windows inert-hooks caveats replaced by the
  native-ports wiring across README/START/AGENT-INSTALL.