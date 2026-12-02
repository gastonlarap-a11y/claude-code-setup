---
description: Flutter widget test request must pull in the testing conventions (ProviderScope overrides, fakes).
tags: [flutter, testing]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a widget test for my Flutter `OrdersScreen`. It shows the list from `ordersProvider` (a
Riverpod provider backed by `OrdersRepository`) and an error message when loading fails.
