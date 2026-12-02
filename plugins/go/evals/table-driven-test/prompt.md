---
description: Go test request must pull in the testing conventions (table-driven, errors.Is, -race).
tags: [go, testing]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write tests for this Go function and tell me how to run them:

```go
var ErrInvalidQuantity = errors.New("invalid quantity")

// ParseQuantity parses a positive integer quantity.
func ParseQuantity(s string) (int, error)
```

It returns `ErrInvalidQuantity` for non-numeric or negative input.
