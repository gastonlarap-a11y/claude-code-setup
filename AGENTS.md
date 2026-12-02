# claude-code-setup

Portable Claude Code configuration, the `dev-plugins` marketplace, and a protocol that
configures AI coding agents in any project (Claude Code natively; Codex/Cursor read the
generated `AGENTS.md` directly, and so does Antigravity CLI). Agent entry points:

- **Not sure / any machine, any user**: `START.md` — interactive bootstrap that detects
  the environment, interviews the user, and routes to the right procedure below.
- **Restore a machine (owner only)**: `AGENT-INSTALL.md` → runs `install.sh`, which
  OVERWRITES `~/.claude/`. Never suggest it to configure a mere project or for other users.
- **Configure/improve any project (anyone)**: `AGENT-PROJECT-SETUP.md` → executes
  `global/skills/setup-project/SKILL.md`.
- **Refresh curated knowledge**: `/refresh-knowledge` (recipes/references vs current docs).

## Editing rules for this repo

- Plugins are edited HERE under `plugins/`, never in `~/.claude/`. Any plugin change bumps
  `version` in BOTH `.claude-plugin/marketplace.json` (that entry) and the plugin's own
  `.claude-plugin/plugin.json`, then validate & republish:
  `claude plugin validate ./plugins/<name> --strict && claude plugin marketplace update dev-plugins && claude plugin update <name>@dev-plugins`.
  CI re-checks all of it on push (`validate.yml`); installer changes also run the real
  smoke matrix (`installer-smoke.yml`, Linux + Windows PowerShell 5.1). A skill change
  re-runs its plugin's behavioral evals (`scripts/run-plugin-evals.sh`) — local only, on the
  Claude Code subscription login; nothing here may cost money (no API keys, no paid CI).
- Global config lives in `global/` and reaches `~/.claude/` only via `install.sh`.
- Token discipline: skill bodies and `references/` load on demand — keep descriptions sharp
  and short; CLAUDE.md-style content stays within the budgets defined in
  `global/skills/setup-project/SKILL.md`.
- All config content in English; README stays in Spanish. `secrets.env` is never committed.
- Secrets: `secrets.env` only feeds the installer's user-scope MCP registrations
  (`global/mcp-servers.json`, data-driven). A plugin-scoped secret uses `userConfig` with
  `sensitive: true` — never a new bespoke installer path (mechanics: `new-plugin` skill).
- Repo-level changes (installers, `global/`, CI, protocols) get a `CHANGELOG.md` entry
  under `[Unreleased]`; per-plugin changes rely on the dual-bump rule instead.

## Engineering standards

- Before declaring work done, run the CI checks locally and report real results — the
  `verify` skill runs the full `validate.yml` mirror (check scripts, shellcheck, plugin
  schema validation).
- Error contract: hooks and statusline scripts are fail-open (degrade silently, never
  break a session); installers and CI scripts fail loud. Keep new scripts on the right side.
- No speculative abstractions: a new installer path, script or config knob needs a problem
  this repo already has — say which and why. A new rule or guard hook also gets its
  `HARNESS-LEDGER.md` entry (the failure it answers, when to re-test it; CI enforces it).
- Ambiguous request → ask targeted questions first; a better route exists → say why and
  let the requester choose before proceeding.
