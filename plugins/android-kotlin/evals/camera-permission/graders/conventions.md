---
type: llm
---

PASS if all of these hold:
1. The request uses `rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission())`
   and checks `ContextCompat.checkSelfPermission` first.
2. A rationale step uses `shouldShowRequestPermissionRationale` before re-requesting.
3. Permanent denial sends the user to the app's settings screen via an intent.
4. The answer mentions declaring `android.permission.CAMERA` in the manifest.

FAIL if any of them is missing.
