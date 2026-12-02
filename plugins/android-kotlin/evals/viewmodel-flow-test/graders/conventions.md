---
type: llm
---

PASS if all of these hold:
1. The repository is mocked with MockK (`mockk<...>()`, `coEvery`/`coVerify`) or replaced by a
   hand-rolled fake — not Mockito.
2. Coroutines run under `runTest` with a test dispatcher (`StandardTestDispatcher` or a
   `MainDispatcherRule` that sets `Dispatchers.Main`).
3. The `uiState` flow is asserted with Turbine (`.test { awaitItem() ... }`).
4. It covers the initial state, the success transition and the error mapping.

FAIL if any of them is missing.
