# Step 2 — audit checklist

Read at step 2 of `SKILL.md`, only when the project already has agent config.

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
  - **Oversized AGENTS.md full of hard-won rules** (each one records a failure already hit):
    never cut them — split by area. Move each rule **verbatim** into a `paths:`-scoped
    `.claude/rules/<area>.md` (provenance line included), keep in AGENTS.md only the
    cross-cutting invariants, and add an "Area rules — read before touching these paths" table
    (glob → rule file): Claude Code loads the rules by path, Codex/Antigravity/Cursor follow
    the table. A long directory map moves verbatim to `docs/LAYOUT.md`, leaving only the
    non-obvious ownership lines ("the only file that may…"). Prove nothing was lost before
    proposing done: every non-blank line of the old file (`git show HEAD:AGENTS.md`) must
    appear in the new AGENTS.md, the rules or the layout doc — report any line that does not.
    Exception: an AGENTS.md that *is* the runbook every session executes (the repo exists to
    run that procedure) loads in full anyway — splitting it saves nothing; keep it.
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
