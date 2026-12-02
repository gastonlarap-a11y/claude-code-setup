---
description: "Trigger-only: runtime-permission wiring in Compose must fire the recipes skill. No conventions grader — the bare model already met it (Opus and Sonnet, 3 runs, 2026-12-02)."
tags: [android-kotlin, recipes]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

In my Jetpack Compose app I need to ask for the camera permission before opening the camera
screen, including the case where the user already denied it permanently. Show me the code.
