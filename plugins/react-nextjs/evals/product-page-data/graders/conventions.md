---
type: llm
---

PASS if all of these hold:
1. The page is a server component that fetches the product on the server — no `useEffect`
   fetching for the initial data.
2. `"use client"` appears only on a small leaf component for the button, not on the page.
3. A missing product calls `notFound()`.
4. The fetch states its caching choice explicitly (`revalidate`, `cache: 'no-store'`, or tags).

FAIL if any of them is missing.
