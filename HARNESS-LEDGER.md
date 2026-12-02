# Harness ledger

Why each standing control in this repo exists, and when it stops earning its place. Never
loaded into an agent's context — it is the maintainer's record, checked by
`scripts/check-ledger.sh` (CI + `verify`).

Rules for this file:
- Every path-scoped rule (`global/rules/*.md`, `.claude/rules/*.md`) and every guard hook
  (`global/hooks/guard-*.sh`) has an entry; a control without one fails CI.
- A new control is added after an OBSERVED failure, and its entry names that failure. Writing
  one up front is allowed but says so — those are the first to re-test.
- `Review by` is a date. On or after it, re-test the control: replay its failure (or run the
  plugin evals for the area) with the control removed. Still needed → push the date; not
  needed → delete the control and its entry. CI warns once the date passes; it does not fail.
- An entry whose path no longer exists fails CI: delete the entry with the control.

Format, one block per control (the check parses `## <path>` and `- Review by: YYYY-MM-DD`):

```markdown
## <repo-relative path>
- Origin: <date> (<commit>) — <the failure it answers, or "written up front">
- Prevents: <what goes wrong without it>
- Retire when: <observable condition>
- Review by: YYYY-MM-DD
```

## global/hooks/guard-git-push.sh
- Origin: 2026-07-04 (5e2ceed) — global rule "never push directly to main" was prose only.
- Prevents: an agent pushing to `main`/`master`, by refspec or from a checked-out main.
- Retire when: every repo it runs in has server-side branch protection that rejects the push
  (private repos on the Free plan cannot, so not before that changes).
- Review by: 2027-06-01

## global/hooks/guard-git-add-all.sh
- Origin: 2026-07-23 (570554a) — "never commit secrets" relied on prose plus the deny list.
- Prevents: `git add -A/--all/./:/` sweeping secrets or runtime files into a commit unseen.
- Retire when: the CLI offers a native staging policy, or gitleaks runs as a pre-commit gate
  in every repo.
- Review by: 2027-06-01

## global/hooks/guard-shell-edit.sh
- Origin: 2026-08-02 (77a9fc6) — measured: 229 shell-heredoc file rewrites against 245 Edit
  calls in one session (whole-file output tokens, no edit tracking).
- Prevents: agents rewriting source files through `python -c`/`sed -i`/redirects.
- 2026-12-02: redirects/tee judge only their destination — it had denied
  `jq … plugin.json > "$TMPDIR/…"` because the READ file looked like a target.
- Retire when: a transcript sample of the current model shows no shell rewrites of source
  files with the guard disabled.
- Review by: 2027-03-01

## global/rules/go.md
- Origin: 2026-07-02 (d277e61) — written up front with the stack plugins; no failure recorded.
- Prevents: unwrapped errors, ctx misuse, wide interfaces, untested races.
- Retire when: the `go` plugin evals show the bare model already meets these (2026-12-02
  baseline: `service-layout` Δ 0 — the model complied without the plugin).
- Review by: 2027-03-01

## global/rules/typescript.md
- Origin: 2026-07-02 (d277e61), Hono/Bun/Jotai sections 2026-07-19 (9f9d8fe) — written up
  front; the stack sections came from a work project, no failure recorded.
- Prevents: `any`, floating promises, default exports; misuse of Hono RPC, Bun APIs, Jotai.
- Retire when: re-test shows compliance without the rule; the Hono/Bun/Jotai sections move to
  that project's own `.claude/rules/` once it is configured with `/setup-project`.
- Review by: 2027-03-01

## global/rules/kotlin.md
- Origin: 2026-07-02 (d277e61) — written up front; no failure recorded.
- Prevents: `GlobalScope`, `!!`, hardcoded dispatchers, swallowed `CancellationException`.
- Retire when: `android-kotlin` evals/re-test show compliance without it.
- Review by: 2027-03-01

## global/rules/dart.md
- Origin: 2026-07-02 (d277e61) — written up front; no failure recorded.
- Prevents: `dynamic`, unawaited futures, builder-method widget trees.
- Retire when: `flutter` evals/re-test show compliance without it.
- Review by: 2027-03-01

## global/rules/csharp.md
- Origin: 2026-07-03 (3151f7d) — written up front with the dotnet plugin; no failure recorded.
- Prevents: null-forgiving abuse, sync-over-async, swallowed exceptions.
- Retire when: re-test in the .NET learning project shows compliance without it.
- Review by: 2027-03-01

## global/rules/java.md
- Origin: 2026-07-19 (9f9d8fe) — written up front; no failure recorded.
- Prevents: framework creep, leaked resources, platform-thread pools for I/O.
- Retire when: re-test shows compliance without it, or no Java work for two review cycles.
- Review by: 2027-03-01

## .claude/rules/shell-scripts.md
- Origin: 2026-12-02 (5ee75a5) — repeated corrections: `-e` in fail-open hooks, missing
  `.ps1` twins, SC2015 passing on the Mac and failing CI's older shellcheck.
- Prevents: hooks that break sessions, PS 5.1 breakage, CI-only shellcheck failures.
- Retire when: each point is mechanically enforced (shellcheck config, a twin-file check).
- Review by: 2027-06-01
