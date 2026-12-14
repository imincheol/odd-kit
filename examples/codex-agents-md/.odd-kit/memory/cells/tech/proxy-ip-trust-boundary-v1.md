---
id: "proxy-ip-trust-boundary-v1"
type: "tech"
category: "Security / HTTP"
revision: "v1"
odd-kit-version: "v2.1.0"
created-at: "2026-01-10"
source-report: "20260110-01-Add-Rate-Limiter-report.md"
related-cells:
  - "memory/cells/tech/http-middleware-pipeline-v1.md"
tags:
  - "rate-limit"
  - "http"
  - "x-forwarded-for"
  - "security"
---

# 🧠 Memory Cell: Reverse-Proxy Client IP Trust Boundary

## Atomic Rule
Never trust the **leftmost** IP address in `X-Forwarded-For` for rate limiting, audit logging, or access control.

## Why
Clients can inject arbitrary comma-separated IPs into an incoming `X-Forwarded-For` header. Reverse proxies append the real peer IP to the **right** side of the list. Reading index `0` allows trivial rate-limit bypass and log forging.

## Canonical Resolution Algorithm
1. If `TRUSTED_PROXIES` is empty or unset, ignore `X-Forwarded-For` completely and use `socket.remoteAddress`.
2. Otherwise, construct `[...xForwardedForList, socket.remoteAddress]` and scan **right to left**.
3. Skip hops belonging to `TRUSTED_PROXIES`.
4. Return the **first untrusted IP** encountered as the canonical client IP.

## Associations
- **Pipeline Ordering**: Applies to all middleware registered in `memory/cells/tech/http-middleware-pipeline-v1.md` (rate limiting, abuse detection, auth audit logs).
- **Originating Task**: `20260110-01-Add-Rate-Limiter` (`Report` Gap Analysis, 2026-01-10).
