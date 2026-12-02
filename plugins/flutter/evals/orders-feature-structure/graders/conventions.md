---
type: llm
---

PASS if all of these hold:
1. Feature-first layout: `lib/features/orders/` split into `presentation/`, `data/` (and
   optionally `domain/`), with shared infrastructure in `lib/core/`.
2. State lives in a Riverpod code-generated notifier (`@riverpod` class / `AsyncNotifier`), not in
   the widget, and the repository is itself provided through Riverpod.
3. The UI renders `AsyncValue` with `.when(data/loading/error)` instead of manual `isLoading` flags.
4. Models are immutable (`freezed`), with JSON mapping kept in the data layer.

FAIL if any of them is missing.
