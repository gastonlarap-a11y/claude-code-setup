---
description: E2e test request in a NestJS + Fastify API must pull in the testing conventions.
tags: [nestjs, testing]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

In my NestJS API (Fastify adapter) write an e2e test for `GET /v1/users/:id`. It should cover a
user that exists, a user that does not exist, and an invalid id. Just show me the test file and
where it goes.
