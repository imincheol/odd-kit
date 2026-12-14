---
id: "20260110-01-Add-Rate-Limiter-order"
odd-kit-version: "v2.1.0"
type: "feat"
status: "approved"
priority: "high"
created-at: "2026-01-10"
summary: "Add per-IP sliding-window rate limiter middleware to public HTTP API"
---

# 📋 Order: Add Per-IP Sliding-Window Rate Limiter

## 0. Origin Prompt (The Source)
> **User Request (Raw)**:
> Add per-IP sliding-window rate limiting (60 req/min, burst 10) to our public HTTP API endpoints, cover burst and window-reset behavior with tests, and update the API limits spec.

## 1. Context & Objective

### 🧐 Issues & Insight
- Public API endpoints currently have no per-client request throttling, leaving downstream workers exposed to burst traffic.
- Middleware execution order matters: throttling must run before authentication DB lookups so abusive traffic is shed early.

### 🎯 Goal
- **Primary**: Implement deterministic per-IP sliding-window rate limiting middleware (`60 req/min`, burst `10`) with standard `429 Too Many Requests` + `Retry-After` headers.
- **Why**: Protect backend capacity while keeping rate-limit behavior verifiable and documented in `docs/specs/api-limits.md`.

## 2. 🧠 Referenced Memory Cells
- [x] `memory/cells/tech/http-middleware-pipeline-v1.md`: Middleware registration order (logging -> rate-limit -> auth -> router).

## 3. Todo List

### Phase 1: Implementation
- [x] Implement sliding-window counter in `src/middleware/rateLimit.ts`.
- [x] Register middleware ahead of auth in `src/server.ts`.

### Phase 2: Verification & Spec Sync
- [x] Add unit tests covering steady rate, burst overflow, window reset, and reverse-proxy IP extraction.
- [x] Update `docs/specs/api-limits.md` with response headers and proxy-trust behavior.

## 4. ✅ Success Criteria
- [x] Requests exceeding `60/min` (after `10` burst) receive HTTP `429` with numeric `Retry-After`.
- [x] All unit tests pass deterministically without wall-clock flakiness.
- [x] `docs/specs/api-limits.md` reflects actual middleware behavior.

---
## ⚖️ Approval
- [x] User Approved (2026-01-10 13:55)
