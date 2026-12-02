---
type: llm
---

PASS if all of these hold:
1. The widget is pumped inside `ProviderScope(overrides: [...])` plus `MaterialApp`, overriding the
   repository (or provider) with a fake or a `mocktail` mock.
2. It covers both the data state and the error state.
3. It settles async work with `tester.pump`/`pumpAndSettle` and finds widgets by text or type.

FAIL if any of them is missing.
