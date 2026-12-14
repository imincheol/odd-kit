# AGENTS.md — ODD Kit Context Protocol for Codex CLI

This repository uses **ODD Kit (Order-Driven Development)** to keep AI coding sessions grounded in physical Git-tracked memory rather than ephemeral chat context.

## Mandatory Turn-0 Bootstrap (Start of Every Session)

Before proposing edits or running destructive commands, execute **Turn-0**:

1. Read `.odd-kit/ODD-KIT-PROMPT-<your-project>.md` completely.
2. Read `.odd-kit/tasks/roadmap.md` to check current priorities.
3. List `.odd-kit/tasks/active/` to see whether an approved `Order` is already in progress.
4. Load any linked Memory Cells listed under `Referenced Memory Cells` in the active `Order` (from `.odd-kit/memory/cells/`).
5. Report your findings concisely and propose either continuing the active `Order` or drafting a new `Order`.

## Trust-Free ORW Golden Rules

1. **No Order, No Action**: Never modify application code or `docs/specs/` without an approved `*-order.md` in `.odd-kit/tasks/active/`.
2. **Order Immutability**: Once approved, do not rewrite an `Order`. Record requirement shifts or newly discovered constraints in `*-workinglog.md` and summarize them in `*-report.md` under **Gap Analysis**.
3. **WorkingLog is Truth**: When execution starts, create `*-workinglog.md` and `*-report.md` together alongside the `Order`. Log every meaningful decision, test run, failure, and root-cause fix chronologically in `WorkingLog`.
4. **Location is State**:
   - `.odd-kit/tasks/active/` = active work (mutable `WorkingLog` / `Report`).
   - `.odd-kit/history/tasks/YYYY/MM/` = archived completed/cancelled work (read-only). Move files only after the user explicitly confirms completion.
5. **Explicit-Based Reasoning**: Cite physical files (e.g., `memory/cells/tech/proxy-ip-trust-boundary-v1.md` or `WorkingLog` timestamps) instead of relying on assumptions.

## Turn-Memory Knowledge Sync (Before Completion)

When the user approves the final `Report`:

1. **TM-0 (Archive)**: Move the completed `Order`, `WorkingLog`, and `Report` triplet from `.odd-kit/tasks/active/` to `.odd-kit/history/tasks/YYYY/MM/`.
2. **TM-1 (Distill)**: Extract reusable architectural decisions, bug root-causes, or patterns into atomic Memory Cells under `.odd-kit/memory/cells/{tech,pattern,decision,issue}/` with cross-links to related cells.
3. **TM-2 (Back-Sync)**: Update relevant specifications in `docs/specs/` so specs always match reality.

## Verification Command

After any change to `.odd-kit/` templates or setup files, verify integrity:

```bash
./.odd-kit/setup/install.sh --verify
```
