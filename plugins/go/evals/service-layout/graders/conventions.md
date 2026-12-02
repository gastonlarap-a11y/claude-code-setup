---
type: llm
---

PASS if all of these hold:
1. Layout: a thin `cmd/<name>/main.go` plus application code under `internal/`, grouped by
   feature/domain (e.g. `internal/order/`), with no `models/`, `utils/` or `helpers/` packages.
2. The not-found case uses a sentinel or typed error (e.g. `ErrNotFound`) wrapped with context via
   `fmt.Errorf("...: %w", err)`, and callers inspect it with `errors.Is`/`errors.As`.
3. Functions doing I/O take `ctx context.Context` as their first parameter.

FAIL if any of them is missing.
