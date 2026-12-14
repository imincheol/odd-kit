# ODD Kit (v2.1.0)

[![E2E Tests](https://github.com/imincheol/odd-kit/actions/workflows/e2e.yml/badge.svg)](https://github.com/imincheol/odd-kit/actions/workflows/e2e.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux-lightgrey.svg)](#1-quickstart-60-seconds)
[![AI Agnostic](https://img.shields.io/badge/Agents-Codex%20%7C%20Claude%20%7C%20Gemini%20%7C%20Cursor-green.svg)](./AI-FRAMEWORKS.md)

> **"Assume Zero Trust, Ensure Total Clarity with Order-Driven Context Management."**
>
> *A lightweight, tool-agnostic context management framework that turns AI coding sessions from amnesiac chat logs into an associative network of verified working memory.*

[English Guide](#-english-guide) · [Quickstart](#1-quickstart-60-seconds) · [Architecture](#3-architecture--core-philosophy) · [Walkthrough Example](#4-end-to-end-walkthrough-example) · [Contributing](#6-contributing) · [한국어 가이드](#-한국어-가이드)

---

# 🌏 English Guide

## Why ODD Kit? (The Core Problem)

AI coding agents (Codex CLI, Claude Code, Gemini, Cursor, Windsurf) are powerful inside a single turn, yet consistently fail across multi-session engineering work:

1. **Context Drift & Amnesia**: As conversations grow or reset, agents forget prior architectural decisions, re-introduce fixed bugs, or invent non-existent specs.
2. **Silent Scope Creep**: Without an explicit pre-approved contract, agents jump straight into editing files based on assumptions rather than verified intent.
3. **Static Docs Don't Solve It**: Dumping long prose into static wiki folders fails because agents either ignore sprawling folders or load stale notes without knowing what relates to the current task.

**ODD (Order-Driven Development)** treats project knowledge not as passive document storage, but as a **living associative network of atomic Memory Cells** anchored in your Git repository and continuously updated through a strict **Order → WorkingLog → Report (ORW)** execution loop.

- **Tool-Agnostic & Zero Runtime Dependencies**: Pure Markdown + portable Bash installer (macOS & Linux). Works with any LLM or IDE.
- **Associative Memory Network**: Completed tasks distill decisions, bug root-causes, and patterns into small, cross-linked **Memory Cells** that split, merge, and evolve over time—so a new session loads only the exact causal graph relevant to the next Order.
- **Trust-Free Accountability**: No Order, no code change. Every step is logged in a `WorkingLog` and reconciled against the original `Order` in a `Report`.

---

## 1. Quickstart (60 Seconds)

### Option A: One-Line Remote Install (Recommended)

Run in the root of any project directory:

```bash
curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash
```

For scripts, CI, or non-interactive terminals:

```bash
curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh \
  | bash -s -- -y --name my-app --goal "Build reliable AI-assisted workflows"
```

### Option B: Install from a Local Clone

```bash
git clone https://github.com/imincheol/odd-kit.git /tmp/odd-kit
cd /path/to/your-project
bash /tmp/odd-kit/odd-kit-template/tool/setup/install.sh --source /tmp/odd-kit/odd-kit-template -y
```

### Verify, Update, or Cleanly Uninstall

```bash
# Verify installation integrity (files, config syntax, placeholder hygiene)
./.odd-kit/setup/install.sh --verify

# Idempotent update (refreshes templates while preserving roadmap.md and docs/specs/README.md)
./.odd-kit/setup/install.sh -y

# Cleanly remove .odd-kit/ (add --purge-specs to also remove generated docs/specs/README.md)
./.odd-kit/setup/install.sh --uninstall -y
```

### Bootstrap Your AI Agent (Turn-0)

Point your AI coding agent (`AGENTS.md`, `CLAUDE.md`, Cursor rules, or first chat turn) to the generated Boot Loader:

```text
Read `.odd-kit/ODD-KIT-PROMPT-<your-project>.md` completely, then run Turn-0 Bootstrap:
check `.odd-kit/tasks/roadmap.md` and `.odd-kit/tasks/active/`, and propose our next Order.
```

> **Codex CLI drop-in example**: See [`examples/codex-agents-md/`](./examples/codex-agents-md/README.md) for a ready-to-copy [`AGENTS.md`](./examples/codex-agents-md/AGENTS.md) and a complete sample `Order` → `WorkingLog` → `Report` → `Memory Cell` set.

---

## 2. Trust-Free Protocol (ORW Lifecycle)

ODD Kit assumes **zero trust** in an agent's short-term memory. Every piece of work passes through three physical artifacts:

| Artifact | Role | Immutability / Lifecycle |
| :--- | :--- | :--- |
| **Order** (`*-order.md`) | **Contract & Plan** — Captures raw user intent, linked Memory Cells, concrete steps, and success criteria. | **Immutable after approval.** No code edits before approval. |
| **WorkingLog** (`*-workinglog.md`) | **Execution Proof** — Real-time chronological log of actions, decisions, bugs, and fixes. | Appended continuously until the user declares "Done". |
| **Report** (`*-report.md`) | **Outcome & Knowledge Sync** — Compares initial Order vs actual result (Gap Analysis) and distills new knowledge into **Specs** and **Memory Cells**. | Finalized at completion; all three files move from `tasks/active/` to `history/tasks/`. |

> **Location is State**: Files inside `.odd-kit/tasks/active/` are live work; files moved to `.odd-kit/history/tasks/YYYY/MM/` are read-only history.

---

## 3. Architecture & Core Philosophy

### The 3 Pillars (Temporal Hierarchy)

| Pillar | Priority | Temporal Focus | Role |
| :--- | :--- | :--- | :--- |
| **`docs/`** | **1 (Highest)** | **Present (The Spec)** | Active blueprint of the system. *"If it is not in the specs, it does not exist."* |
| **`odd-kit-template/`** | **2 (High)** | **Future (The Frame)** | Distributable templates and installer used to bootstrap ODD Kit in other projects. |
| **`.odd-kit/`** | **3 (Standard)** | **Past ~ Present (The Engine)** | Local working memory, associative Memory Cells, active Orders, and archived history. |

### Turn-Based Operational Lifecycle

| Turn | Phase | What Happens |
| :--- | :--- | :--- |
| **Turn-0** | **Bootstrap** | Agent reads `ODD-KIT-PROMPT-<project>.md`, `tasks/roadmap.md`, and `tasks/active/` to restore project identity without relying on chat history. |
| **Turn-Order** | **Execution** | `TO-1` creates an Order, gets approval, runs work while logging to `WorkingLog`, and writes `Report`; `TO-2` performs micro-sync of key decisions. |
| **Turn-Memory** | **Knowledge Sync** | `TM-0` archives completed ORW triplets to `history/`; `TM-1` distills reusable facts/bug fixes into linked **Memory Cells**; `TM-2` back-syncs `docs/specs/`. |

### System Diagram

```mermaid
graph TD
    Root[Project Root] --> Specs["docs/specs/ (Present Blueprint)"]
    Root --> Engine[".odd-kit/ (Working Context Engine)"]

    subgraph "Engine Context (.odd-kit/)"
        Engine --> Boot["ODD-KIT-PROMPT-<project>.md (Boot Loader)"]
        Engine --> Cells["memory/cells/ (Associative Memory Network)"]
        Engine --> Active["tasks/active/ (Active ORW Triplets)"]
        Engine --> Hist["history/tasks/ (Archived ORW Records)"]
        Engine --> Setup["setup/install.sh (Verify / Update / Uninstall)"]
    end

    Active -- "TM-0 Archive" --> Hist
    Hist -- "TM-1 Distill & Link" --> Cells
    Cells -- "TM-2 Back-Sync" --> Specs
    Cells -. "Referenced in new Order" .-> Active
```

---

## 4. End-to-End Walkthrough Example

Suppose you ask your AI agent to add rate limiting to an API service.

**Step 1 — Order (`.odd-kit/tasks/active/20260110-01-Add-Rate-Limiter-order.md`)**
```markdown
---
id: "20260110-01-Add-Rate-Limiter-order"
type: "feat"
status: "approved"
created-at: "2026-01-10"
summary: "Add per-IP sliding-window rate limiter middleware"
---
## Referenced Memory Cells
- [x] `memory/cells/tech/http-middleware-pipeline-v1.md`: middleware ordering constraint

## Todo List
- [ ] Implement sliding-window counter in `src/middleware/rateLimit.ts`
- [ ] Add unit tests for burst & window reset behavior
- [ ] Update API spec in `docs/specs/api-limits.md`
```

**Step 2 — WorkingLog (`20260110-01-Add-Rate-Limiter-workinglog.md`)**
```markdown
### 2026-01-10 14:20 - Edge case discovered
- **Action**: Added burst test; found reverse-proxy `X-Forwarded-For` header spoofing bug.
- **Decision**: Trust only the rightmost non-private proxy hop via `TRUSTED_PROXIES`.
- **Next**: Extract proxy-hop parsing rule into a reusable Memory Cell during Report.
```

**Step 3 — Report & Associative Memory Cell Distillation**
When you approve completion, the agent updates `*-report.md`, archives the triplet to `.odd-kit/history/tasks/2026/01/`, updates `docs/specs/api-limits.md`, and creates an atomic cell:
- `.odd-kit/memory/cells/tech/proxy-ip-trust-boundary-v1.md` (linked to `http-middleware-pipeline-v1.md`).

Next week, in a **completely fresh AI session**, a new Order touching authentication or IP logging automatically pulls `proxy-ip-trust-boundary-v1.md` during Turn-0—preventing the same proxy-spoofing mistake from ever happening again.

---

## 5. How ODD Kit Compares

See [`AI-FRAMEWORKS.md`](./AI-FRAMEWORKS.md) for a detailed analysis of how ODD Kit complements **Spec Kit** and **Claude Skills**.

| Dimension | **ODD Kit** | **Spec Kit** | **Claude Skills / `AGENTS.md`** |
| :--- | :--- | :--- | :--- |
| **Primary Focus** | Associative working context & session continuity | Specification-first gated workflows | Reusable procedural skills & static instructions |
| **Core Mechanism** | ORW contracts + linked atomic Memory Cells | Spec → Technical Plan gates | `SKILL.md` / static system instructions |
| **Agent Lock-in** | None (pure Markdown + Bash) | Low (CLI-oriented) | Tool-specific (Claude / agent conventions) |
| **Best Used Together** | Use ODD Kit as the persistent project brain; pair with Spec Kit for upfront specs and Skills for repeatable automation. | | |

---

## 6. Contributing

Contributions are warmly welcomed! Please read [`CONTRIBUTING.md`](./CONTRIBUTING.md) and run the automated clean-directory E2E test suite before opening a PR:

```bash
bash scripts/test-e2e.sh
```

## 7. Documentation & Specifications

- **Project Specifications**: [`docs/project/specs/README.md`](./docs/project/specs/README.md)
  - [`00-project-structure-spec.md`](./docs/project/specs/00-project-structure-spec.md)
  - [`05-installer-mechanism-spec.md`](./docs/project/specs/05-installer-mechanism-spec.md)
  - [`06-readme-spec.md`](./docs/project/specs/06-readme-spec.md)
- **ODD Protocol Specifications**:
  - [`docs/odd/specs/01-trust-free-protocol-spec.md`](./docs/odd/specs/01-trust-free-protocol-spec.md)
  - [`docs/odd/specs/02-identity-and-goals-spec.md`](./docs/odd/specs/02-identity-and-goals-spec.md)
  - [`docs/odd/specs/03-operational-lifecycle-spec.md`](./docs/odd/specs/03-operational-lifecycle-spec.md)
  - [`docs/odd/specs/07-role-spec.md`](./docs/odd/specs/07-role-spec.md)
- **Origin Philosophy**:
  - [`docs/project/origin/01-project-structure-philosophy.md`](./docs/project/origin/01-project-structure-philosophy.md)
  - [`docs/odd/origin/02-trust-free-opr-philosophy.md`](./docs/odd/origin/02-trust-free-opr-philosophy.md)
  - [`docs/odd/origin/03-template-philosophy.md`](./docs/odd/origin/03-template-philosophy.md)
- **Changelog**: [`CHANGELOG.md`](./CHANGELOG.md)

## 8. License

Released under the [MIT License](./LICENSE).

---

# 🇰🇷 한국어 가이드

> **"불신을 전제로, 오더 기반 작업 맥락과 연상 관계망으로 완전한 명확성을 확보합니다."**

## 왜 ODD Kit인가요?

AI 코딩 에이전트(Codex, Claude Code, Gemini, Cursor 등)는 대화가 길어지거나 세션이 바뀌면 이전 설계 결정을 잊고(Context Drift), 승인 없이 임의로 코드를 수정하며, 정적인 문서 폴더는 제대로 참조하지 못합니다.

**ODD(Order-Driven Development)**는 단순한 문서 보관이 아니라, **불변 오더(Order) → 실행 증명(WorkingLog) → 결과 환원(Report)** 사이클을 통해 프로젝트 지식을 **서로 연결된 원자적 메모리 셀(Memory Cells)의 연상 관계망**으로 관리하는 도구 독립적(Markdown + Bash) 작업 맥락 관리 프레임워크입니다.

## 🛠️ 1. 빠른 설치 (Quickstart)

```bash
# 원격 원라인 설치 (macOS / Linux)
curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash

# 비대화형(CI/스크립트) 설치
curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh \
  | bash -s -- -y --name my-app --goal "AI 협업 맥락 관리"

# 설치 무결성 검증 / 멱등 업데이트 / 깔끔한 삭제
./.odd-kit/setup/install.sh --verify
./.odd-kit/setup/install.sh -y
./.odd-kit/setup/install.sh --uninstall -y
```

## 🏗️ 2. 핵심 철학: 3대 기둥 (The 3 Pillars)

| 폴더 | 중요도 | 시간적 관점 | 역할 |
| :--- | :--- | :--- | :--- |
| **`docs/`** | **최우선 (1)** | **현재 (Present)** | 프로젝트의 현행 설계도. 스펙에 없는 기능은 존재하지 않습니다. |
| **`odd-kit-template/`** | **높음 (2)** | **미래 (Future)** | 타 프로젝트에 ODD Kit을 이식할 때 사용하는 배포 원형 및 인스톨러. |
| **`.odd-kit/`** | **보통 (3)** | **과거 ~ 현재 (Past~Now)** | 부트로더, 연상 메모리 셀, 활성 ORW 작업대, 완료 히스토리를 관리하는 엔진룸. |

## 🛡️ 3. 불신 기반 ORW 프로토콜 & 연상 메모리 셀

1. **오더 (Order)**: 에이전트가 이해한 계획과 참조할 메모리 셀을 제시하고 **사용자의 명시적 승인**을 받습니다. 승인된 오더는 수정하지 않습니다.
2. **워킹로그 (WorkingLog)**: 실행 과정, 의사결정, 버그 수정 이력을 시간순으로 기록하며 사용자가 완료를 선언할 때까지 보완합니다.
3. **리포트 (Report) & 지식 환원**: 초기 오더 대비 변경점(Gap Analysis)을 요약하고, 재사용 가능한 결정·버그 해결 지식을 **원자적 메모리 셀(Memory Cell)**로 분할·병합·연결하여 다음 세션의 새 오더가 즉시 참조할 수 있게 합니다.

## 🔄 4. 운영 생애주기 (Turn-Based Lifecycle)

| 단계 | 명칭 | 기능 |
| :--- | :--- | :--- |
| **Turn-0** | **Bootstrap** | 세션 시작 시 `ODD-KIT-PROMPT-<프로젝트>.md`와 로드맵·활성 오더를 읽어 컨텍스트를 복원합니다. |
| **Turn-Order** | **Execution** | 승인된 오더를 기반으로 실행·워킹로그 기록·리포트 작성 및 수시 마이크로 동기화를 수행합니다. |
| **Turn-Memory** | **Sync** | 완료된 ORW 세트를 `history/`로 아카이빙하고, 메모리 셀로 응축한 뒤 `docs/specs/`로 역동기화합니다. |

## 📁 5. 폴더 구조 & 기여

```text
[Project Root]
 ├── docs/specs/                       # 🏛️ Specs (현재 - 현행 설계도)
 └── .odd-kit/                         # 🧠 Engine (작업 맥락 및 연상 메모리)
     ├── .odd-kit-config               #    - 프로젝트 메타데이터
     ├── ODD-KIT-PROMPT-<project>.md   #    - 부트 로더 (Turn-0 진입점)
     ├── memory/cells/                 #    - 연상 관계망 기반 원자 메모리 셀
     ├── tasks/active/                 #    - 활성 Order / WorkingLog / Report
     ├── history/tasks/                #    - 아카이빙된 완료 이력
     └── setup/install.sh              #    - 검증(--verify)·업데이트·삭제(--uninstall)
```

자세한 기여 방법은 [`CONTRIBUTING.md`](./CONTRIBUTING.md), E2E 테스트는 `bash scripts/test-e2e.sh`, 라이선스는 [`MIT License`](./LICENSE)를 참고하십시오.
