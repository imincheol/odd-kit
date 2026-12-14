# 🛠️ Development: Installer Mechanism (v2.1.0)

> **"The installer is the gatekeeper of project identity."**

## 1. Overview
`odd-kit-template/tool/setup/install.sh` is a portable, cross-platform (macOS + Linux) **Bootstrap & Lifecycle CLI** and **Context Injector**. It installs or updates ODD Kit cleanly from either a local `odd-kit-template/` directory or GitHub Raw (`https://raw.githubusercontent.com/imincheol/odd-kit/<ref>/odd-kit-template/...`), validates installation integrity, and supports clean removal.

## 2. Canonical Entry Point & CLI Modes
- **Remote One-Liner**:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash
  ```
- **Non-Interactive / CI Mode**:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash -s -- -y --name my-app --goal "Associative context management"
  ```
- **Lifecycle Modes**:
  - Default: Install or idempotent update (`FORCE_UPDATE=false` preserves user-edited `tasks/roadmap.md`, `history/README.md`, and `docs/specs/README.md`).
  - `--verify`: Validates `.odd-kit-config`, checks all 14 required files for existence/non-empty/non-404 status, verifies executable permissions, and confirms zero unresolved setup-time placeholders.
  - `--uninstall [-y] [--purge-specs]`: Safely removes the `.odd-kit/` workspace (with path traversal guards) while preserving user specs unless `--purge-specs` is explicitly passed.
  - `--source <dir>` / `--remote` / `--ref <git-ref>` / `--repo-url <url>`: Selects local vs pinned remote template source.

## 3. Dynamic Identity Injection (Critical)
- **Dynamic Entry Point**: Prompts via `/dev/tty` (when interactive) or accepts `--name`/`--goal` flags to generate `ODD-KIT-PROMPT-{{PROJECT-NAME}}.md`.
- **Portable Literal Placeholder Replacement**: Substitutes `{{PROJECT-NAME}}`, `{{PROJECT-GOAL}}`, `{{ODD-KIT-PROMPT-NAME}}`, `{{ODD-KIT-DIR}}`, and `{{SPECS-DIR}}` via POSIX `awk` using literal `index()`/`substr()` matching (safe on both BSD/macOS and GNU/Linux, immune to `&`/`|`/`\` metacharacters).
- **Strict Fetch Safety**: Uses `curl -fsSL` with atomic temp files so HTTP 404/network errors abort immediately rather than writing corrupted `"404: Not Found"` payloads.

## 4. Pillar Sync (Structure Creation)
The installer synchronizes all required template pillars:
- **Specs Guide**: `docs/specs/README.md` (created if absent, preserved on updates).
- **Internal Engine**: `.odd-kit/` containing Boot Loader, ORW templates (`order-template.md`, `report-template.md`, `workinglog-template.md`), `tasks/roadmap.md`, `memory/` (`cells/tech/odd-kit-system-v200.md`, `template/history-template.md`, `template/summary-template.md`), `history/`, and `setup/`.

## 5. Migration Mode
When `.odd-kit/.odd-kit-config` already exists, the installer switches to update mode (`IS_UPDATE=true`), preserves existing user data, and points to `ODD-KIT-MIGRATION.md`.

---
**Verified by Memory Cell**: `odd-kit-installer-spec.md`, `odd-kit-naming-spec.md`
