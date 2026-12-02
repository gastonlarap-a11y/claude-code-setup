---
description: React component test request must pull in the testing conventions (RTL, userEvent, MSW).
tags: [react-nextjs, testing]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write tests for my React `LoginForm` component. It posts email and password to `/api/login` and
shows "Invalid credentials" when the API answers 401.
