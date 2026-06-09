---
paths:
  - "**/rest/**"
  - "**/controllers/**"
  - "**/api/**"
---

# REST API conventions

Loads only when working in the REST layer. Generic, stack-agnostic good practice.

## Boundaries
- Keep controllers **thin**: validate input, call a service, map the result.
  No business logic or data-access in the REST layer.
- Validate and sanitize all client input at the boundary — never trust it.
- Expose DTOs, not internal domain/DB entities, so storage changes don't leak
  into the API contract.

## Errors
- Return a consistent error shape (e.g. `{ "error": { "code", "message" } }`).
- Never leak stack traces, SQL, or internal details to clients; log them instead.
