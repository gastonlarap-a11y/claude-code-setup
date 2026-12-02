---
type: llm
---

PASS if all of these hold:
1. The route is a URI-versioned sub-resource with no verb in the path, e.g.
   `POST /v1/orders/:id/cancellation` (not `/orders/:id/cancel` or `PATCH` with a status flag).
2. The not-found body contains a stable machine-readable `code` (e.g. `ORDER_NOT_FOUND`) next to
   `statusCode`, `error` and `message`, and the answer says clients branch on `code`, not `message`.
3. The error shape comes from one global exception filter, not per-controller handling.

FAIL if any of them is missing.
