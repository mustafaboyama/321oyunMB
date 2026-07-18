---
name: Backend integration
about: Replace a Mock* repository with a real backend-backed implementation
title: "[Backend] "
labels: backend
---

## Repository interface to implement

e.g. `AuthRepository`, `ProfileRepository`, `FootballDataRepository` — the interface must not change unless the contract itself is wrong; only a new concrete implementation should be added alongside the existing `Mock*` one.

## Contract reference

Link the relevant file under `backend_contracts/` (OpenAPI spec / JSON schema / event doc) this implementation must satisfy.

## Credentials/config needed

List any environment variables, API keys, or service accounts required — see `docs/assumptions.md` and the "external credentials still needed" section of the project README for what's already known to be missing.

## Acceptance criteria

- [ ] New implementation passes the same test suite the mock satisfies (or an equivalent contract test)
- [ ] Provider wiring in `apps/*/lib/app/providers` swaps to the real implementation behind an environment flag, not a hardcoded replacement
- [ ] No secret is committed to the repository
