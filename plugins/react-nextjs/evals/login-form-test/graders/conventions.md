---
type: llm
---

PASS if all of these hold:
1. Vitest + React Testing Library, with interactions through `userEvent` (not `fireEvent`).
2. Elements are queried by role or label (`getByRole`, `getByLabelText`), not `data-testid`.
3. The HTTP call is mocked at the network edge with an MSW handler for `/api/login` — not by
   mocking `fetch`/`axios` directly.
4. The async error message is awaited with `findBy*` or `waitFor`, without arbitrary sleeps.

FAIL if any of them is missing.
