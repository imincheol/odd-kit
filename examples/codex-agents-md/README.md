# Codex CLI (`AGENTS.md`) + ODD Kit Example

This example shows how to integrate **ODD Kit** with **OpenAI Codex CLI** (or any agent that reads `AGENTS.md`) in under 60 seconds, along with one complete **Order → WorkingLog → Report → Memory Cell** artifact set.

## Directory Layout

```text
examples/codex-agents-md/
├── AGENTS.md                                                           # Drop-in Codex CLI bridge enforcing Turn-0 & ORW
├── README.md                                                           # This guide
└── .odd-kit/
    ├── tasks/
    │   └── active/
    │       ├── 20260110-01-Add-Rate-Limiter-order.md                   # Immutable approved contract
    │       ├── 20260110-01-Add-Rate-Limiter-workinglog.md              # Chronological execution & decision log
    │       └── 20260110-01-Add-Rate-Limiter-report.md                  # Final Gap Analysis & knowledge sync
    └── memory/
        └── cells/
            └── tech/
                └── proxy-ip-trust-boundary-v1.md                       # Distilled atomic Memory Cell
```

## Quick Setup in Your Repository

1. Install ODD Kit in your project root:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash
   ```
2. Copy [`AGENTS.md`](./AGENTS.md) into your repository root and replace `<your-project>` with your project name.
3. Launch Codex CLI (`codex`). On Turn-0, Codex will read `.odd-kit/ODD-KIT-PROMPT-<your-project>.md`, inspect `roadmap.md` and `tasks/active/`, and propose an `Order` before editing code.

## Sample Artifacts Included

- **Order**: [`20260110-01-Add-Rate-Limiter-order.md`](./.odd-kit/tasks/active/20260110-01-Add-Rate-Limiter-order.md) — approved plan referencing prior middleware memory and explicit success criteria.
- **WorkingLog**: [`20260110-01-Add-Rate-Limiter-workinglog.md`](./.odd-kit/tasks/active/20260110-01-Add-Rate-Limiter-workinglog.md) — chronological implementation trace capturing an `X-Forwarded-For` spoofing edge case discovered during testing.
- **Report**: [`20260110-01-Add-Rate-Limiter-report.md`](./.odd-kit/tasks/active/20260110-01-Add-Rate-Limiter-report.md) — Order-vs-Actual Gap Analysis and verification checklist.
- **Memory Cell**: [`proxy-ip-trust-boundary-v1.md`](./.odd-kit/memory/cells/tech/proxy-ip-trust-boundary-v1.md) — reusable atomic technical cell distilled from the bug fix so future sessions avoid repeating the same mistake.
