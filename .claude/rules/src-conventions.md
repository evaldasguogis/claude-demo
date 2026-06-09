---
paths:
  - "src/**"
---

# Conventions for files under src/

These load only when Claude is working with files in `src/` — keeping CLAUDE.md
lean while still enforcing area-specific rules.

- Keep modules small and single-purpose.
- Public functions get a short doc comment explaining intent, not mechanics.
- No new global state — pass dependencies explicitly.
