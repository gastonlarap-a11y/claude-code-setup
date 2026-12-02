---
type: llm
---

PASS if all of these hold:
1. The test is table-driven: a slice of named cases iterated with `t.Run(tt.name, ...)`.
2. Error cases are asserted with `errors.Is(err, ErrInvalidQuantity)`, never by comparing
   `err.Error()` strings.
3. The run command includes the race detector (`go test ./... -race`, optionally `-shuffle=on`).

FAIL if any of them is missing.
