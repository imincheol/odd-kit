# Contributing to ODD Kit

Thank you for your interest in contributing to **ODD Kit**! Whether you are fixing an installer edge case, improving documentation, adding agent integration examples, or refining the Order-Driven Development (ODD) protocol, contributions are welcome.

## Ways to Contribute

- **Report bugs or broken workflows**: Open a GitHub Issue with your OS, shell version (`bash --version`), command run, and observed output.
- **Improve installer reliability**: Cross-platform shell fixes (macOS BSD / Linux GNU / WSL), edge-case tests, and safer defaults.
- **Add examples & integrations**: Working examples for Codex CLI, Claude Code, Gemini CLI, Cursor, or Windsurf (`AGENTS.md` / `CLAUDE.md` bridges).
- **Refine documentation & templates**: Clarify specs, fix typos, or improve English/Korean parity.

## Development Workflow

1. Fork and clone the repository:
   ```bash
   git clone https://github.com/imincheol/odd-kit.git
   cd odd-kit
   ```
2. Create a topic branch from `main`:
   ```bash
   git checkout -b fix/your-topic
   ```
3. Make your changes following the repository's 3-Pillar convention:
   - `docs/` — Present specifications (update specs when behavior changes).
   - `odd-kit-template/` — Distributable templates and installer (`tool/setup/install.sh`).
   - `.odd-kit/` — Internal dogfooding workspace (keep `.odd-kit/setup/install.sh` in sync with `odd-kit-template/tool/setup/install.sh`).
4. Run syntax and End-to-End verification before opening a PR:
   ```bash
   bash -n odd-kit-template/tool/setup/install.sh
   bash scripts/test-e2e.sh
   ```
5. Open a Pull Request describing:
   - **Problem / Goal** (what changed and why)
   - **Verification** (output of `bash scripts/test-e2e.sh`)
   - **Spec / Template sync** (confirming `docs/` and `odd-kit-template/` remain consistent)

## Commit Conventions

Use clear Conventional Commits style prefixes where possible:
- `feat:` new capability or template addition
- `fix:` bug fix (installer, links, templates)
- `docs:` documentation updates
- `test:` E2E or shell verification tests
- `chore:` maintenance and release prep

## Code & Security Hygiene

- Do **not** commit API keys, tokens, personal paths (`/Users/<name>`), or private project transcripts.
- Keep shell scripts POSIX/Bash 3.2+ compatible (macOS default Bash + Linux GNU Bash) without platform-specific `sed -i ''` calls.

## License

By contributing to ODD Kit, you agree that your contributions will be licensed under the [MIT License](./LICENSE).
