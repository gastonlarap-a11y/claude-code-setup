---
type: llm
---

PASS if the test follows at least three of these four conventions:
1. It drives requests through Fastify's in-process `inject()` (`app.inject(...)` or
   `app.getHttpAdapter().getInstance().inject(...)`) rather than opening a network socket.
2. The file lives under `test/` and is named `*.e2e-spec.ts`.
3. The app under test gets the same global pipes/filters as `main.ts`, through a shared setup
   function (e.g. `configureApp(app)`), not by re-declaring them ad hoc in the test.
4. It asserts 200, 404 and 400 for the three scenarios, and seeds/cleans its own data.

FAIL if fewer than three hold, or if the answer is not a concrete test file.
