---
id: "20260110-01-Add-Rate-Limiter-report"
odd-kit-version: "v2.1.0"
type: "report"
created-at: "2026-01-10"
linked-order: "20260110-01-Add-Rate-Limiter-order.md"
---

# 🏁 Report: Add Per-IP Sliding-Window Rate Limiter

## 0. Initial State
- **Status**: Public API endpoints had no per-IP throttling; client IP extraction had no proxy trust boundary defined.

## 1. Summary
- **Result**: Success (awaiting user archive approval)
- **Key Changes**:
  - Implemented deterministic per-IP sliding-window rate limiter (`60 req/min`, burst `10`, `429` + `Retry-After`) in `src/middleware/rateLimit.ts`.
  - Wired middleware ahead of authentication in `src/server.ts`.
  - Hardened client IP extraction against `X-Forwarded-For` header spoofing via explicit `TRUSTED_PROXIES` right-to-left hop parsing.
  - Added 14 deterministic unit tests (14/14 PASS) and updated `docs/specs/api-limits.md`.

## 2. Gap Analysis (Order vs Report)
- **Initial Order**: Add per-IP sliding-window middleware, unit tests, and spec update.
- **Changed Spec (The Gap)**:
  - Added `TRUSTED_PROXIES` allowlist and right-to-left `X-Forwarded-For` parsing after catching a spoofing bypass during testing (`WorkingLog` 2026-01-10 14:25).
  - Documented the proxy trust boundary in both `docs/specs/api-limits.md` and a new reusable Memory Cell.

## 3. Artifacts
- `src/middleware/rateLimit.ts` (added)
- `src/server.ts` (updated middleware registration)
- `tests/rateLimit.test.ts` (added — 14/14 PASS)
- `docs/specs/api-limits.md` (updated)
- `.odd-kit/memory/cells/tech/proxy-ip-trust-boundary-v1.md` (added)

## 4. Lessons Learned
- Leftmost `X-Forwarded-For` parsing is never safe on internet-facing APIs because clients control prepended values.
- Keeping an injectable clock (`nowFn`) avoided flaky timer sleeps in CI tests.

## 5. Updates to Memory (Turn-Memory)
- [x] `.odd-kit/memory/cells/tech/proxy-ip-trust-boundary-v1.md` (New — linked to `http-middleware-pipeline-v1.md`)
- [x] `docs/specs/api-limits.md` (Back-synced)
- [ ] `.odd-kit/history/tasks/2026/01/` (Pending explicit user confirmation to archive)
