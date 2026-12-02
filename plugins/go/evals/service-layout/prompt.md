---
description: Go service design question must apply the architecture conventions.
tags: [go, architecture]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm starting a Go HTTP service for billing that manages orders. Propose the directory layout, and
show how the order service should return an error when the repository can't find an order.
