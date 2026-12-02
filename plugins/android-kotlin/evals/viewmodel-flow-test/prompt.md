---
description: Android ViewModel test request must pull in the testing conventions (MockK, runTest, Turbine).
tags: [android-kotlin, testing]
runs: 2
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a unit test for my Android `ProfileViewModel`. It exposes
`uiState: StateFlow<ProfileUiState>` (Loading, Loaded(profile), Error(message)) and loads the
profile from `ProfileRepository`, whose `suspend fun getProfile(id: String): Profile` can throw.
