---
description: Endpoint design question must apply the API conventions (paths, error envelope).
tags: [nestjs, api-conventions]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm adding an endpoint to our NestJS API that cancels an order. What route and HTTP method should
it use, and what exactly should the response body look like when the order doesn't exist?
