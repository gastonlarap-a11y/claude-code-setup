---
description: Runtime-permission wiring in Compose must pull in the recipes skill.
tags: [android-kotlin, recipes]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

In my Jetpack Compose app I need to ask for the camera permission before opening the camera
screen, including the case where the user already denied it permanently. Show me the code.
