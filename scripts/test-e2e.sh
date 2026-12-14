#!/usr/bin/env bash
set -euo pipefail

# ODD Kit Clean-Directory End-to-End Test Suite
# Verifies: install -> verify -> idempotent update -> uninstall -> reinstall
# across local source, piped stdin (curl|bash simulation), local HTTP curl|bash,
# and live remote GitHub raw fetch (imincheol/odd-kit@main).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INSTALLER="${REPO_ROOT}/odd-kit-template/tool/setup/install.sh"
TEMPLATE_DIR="${REPO_ROOT}/odd-kit-template"

RUN_REMOTE=true
if [ "${1:-}" = "--local-only" ]; then
    RUN_REMOTE=false
fi

PASS_COUNT=0
assert_ok() {
    local label="$1"
    PASS_COUNT=$((PASS_COUNT + 1))
    echo "[PASS #${PASS_COUNT}] ${label}"
}

fail() {
    echo "[FAIL] $*" >&2
    exit 1
}

TMP_BASE="$(mktemp -d "${TMPDIR:-/tmp}/odd-kit-e2e.XXXXXX")"
HTTP_PID=""
cleanup() {
    if [ -n "$HTTP_PID" ]; then
        kill "$HTTP_PID" 2>/dev/null || true
    fi
    rm -rf "$TMP_BASE"
}
trap cleanup EXIT

echo "=== ODD Kit E2E Test Suite ==="
echo "Repo root : ${REPO_ROOT}"
echo "Installer : ${INSTALLER}"
echo "Temp base : ${TMP_BASE}"
echo ""

# 0. Syntax & CLI metadata checks
bash -n "$INSTALLER"
assert_ok "bash -n syntax check passes"

bash "$INSTALLER" --version | grep -q "^odd-kit v"
assert_ok "--version prints valid version"

bash "$INSTALLER" --help | grep -q "Usage:"
assert_ok "--help prints usage"

# 1. Local clean-dir lifecycle: install -> verify -> edit user files -> update (preserve) -> uninstall -> reinstall
WORK_LOCAL="${TMP_BASE}/clean-local"
mkdir -p "$WORK_LOCAL"
pushd "$WORK_LOCAL" >/dev/null

bash "$INSTALLER" --source "$TEMPLATE_DIR" -y \
    --name "alpha-demo" \
    --goal "Context & Memory | Sync / Fast"
assert_ok "Local clean install succeeds with special characters in goal"

./.odd-kit/setup/install.sh --verify
assert_ok "Local --verify passes (14 files, 0 placeholders, 0 404s)"

# shellcheck disable=SC1091
source ./.odd-kit/.odd-kit-config
[ "$ODDKIT_PROJECT_NAME" = "alpha-demo" ] || fail "Project name mismatch: $ODDKIT_PROJECT_NAME"
[ "$ODDKIT_PROJECT_GOAL" = "Context & Memory | Sync / Fast" ] || fail "Project goal mismatch: $ODDKIT_PROJECT_GOAL"
grep -Fq "Context & Memory | Sync / Fast" ./.odd-kit/setup/ODD-KIT-INIT.md || fail "Goal not substituted in ODD-KIT-INIT.md"
assert_ok "Config sourcing and literal placeholder substitution verified"

echo "USER_CUSTOM_ROADMAP_MARKER" >> ./.odd-kit/tasks/roadmap.md
echo "USER_CUSTOM_SPECS_MARKER" >> ./docs/specs/README.md
./.odd-kit/setup/install.sh --source "$TEMPLATE_DIR" -y
grep -Fq "USER_CUSTOM_ROADMAP_MARKER" ./.odd-kit/tasks/roadmap.md || fail "Update overwrote roadmap.md"
grep -Fq "USER_CUSTOM_SPECS_MARKER" ./docs/specs/README.md || fail "Update overwrote docs/specs/README.md"
./.odd-kit/setup/install.sh --verify
assert_ok "Idempotent update preserves user-edited roadmap.md & docs/specs/README.md"

./.odd-kit/setup/install.sh --uninstall -y
[ ! -d ./.odd-kit ] || fail ".odd-kit still exists after --uninstall"
[ -f ./docs/specs/README.md ] || fail "docs/specs/README.md was deleted without --purge-specs"
assert_ok "Uninstall removes .odd-kit while preserving docs/specs"

bash "$INSTALLER" --source "$TEMPLATE_DIR" -y --name "alpha-reinstall" --goal "Reinstall check"
./.odd-kit/setup/install.sh --verify
[ -f ./.odd-kit/ODD-KIT-PROMPT-alpha-reinstall.md ] || fail "Reinstalled Boot Loader missing"
assert_ok "Clean reinstall after uninstall succeeds and verifies"

./.odd-kit/setup/install.sh --uninstall --purge-specs -y
[ ! -d ./.odd-kit ] || fail ".odd-kit still exists after purge uninstall"
[ ! -f ./docs/specs/README.md ] || fail "docs/specs/README.md still exists after --purge-specs"
assert_ok "Uninstall with --purge-specs cleanly removes all generated files"

popd >/dev/null

# 2. Piped execution test (simulates `curl -fsSL ... | bash -s -- ...`)
WORK_PIPE="${TMP_BASE}/clean-pipe"
mkdir -p "$WORK_PIPE"
pushd "$WORK_PIPE" >/dev/null

cat "$INSTALLER" | bash -s -- --source "$TEMPLATE_DIR" -y --name "pipe-demo" --goal "Piped install check"
./.odd-kit/setup/install.sh --verify
./.odd-kit/setup/install.sh --uninstall --purge-specs -y
[ ! -d ./.odd-kit ] || fail "Piped test uninstall failed"
assert_ok "Piped stdin execution (curl|bash simulation) install -> verify -> uninstall succeeds"

popd >/dev/null

# 3. Full post-merge curl|bash HTTP simulation via ephemeral local HTTP server (if python3 available)
if command -v python3 >/dev/null 2>&1; then
    PORT="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')"
    python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$REPO_ROOT" >/dev/null 2>&1 &
    HTTP_PID=$!
    sleep 0.5

    WORK_HTTP="${TMP_BASE}/clean-http"
    mkdir -p "$WORK_HTTP"
    pushd "$WORK_HTTP" >/dev/null

    curl -fsSL "http://127.0.0.1:${PORT}/odd-kit-template/tool/setup/install.sh" \
        | bash -s -- --repo-url "http://127.0.0.1:${PORT}" -y --name "http-demo" --goal "Exact post-merge curl|bash test"
    ./.odd-kit/setup/install.sh --verify
    ./.odd-kit/setup/install.sh --repo-url "http://127.0.0.1:${PORT}" -y
    ./.odd-kit/setup/install.sh --verify
    ./.odd-kit/setup/install.sh --uninstall --purge-specs -y
    [ ! -d ./.odd-kit ] || fail "HTTP curl|bash uninstall failed"

    # Re-run after uninstall
    curl -fsSL "http://127.0.0.1:${PORT}/odd-kit-template/tool/setup/install.sh" \
        | bash -s -- --repo-url "http://127.0.0.1:${PORT}" -y --name "http-rerun" --goal "Post-uninstall curl|bash rerun"
    ./.odd-kit/setup/install.sh --verify
    ./.odd-kit/setup/install.sh --uninstall --purge-specs -y

    popd >/dev/null
    kill "$HTTP_PID" 2>/dev/null || true
    HTTP_PID=""
    assert_ok "Exact post-merge curl|bash HTTP lifecycle (install -> verify -> update -> uninstall -> reinstall) succeeds"
fi

# 4. Remote GitHub raw fetch test (against https://raw.githubusercontent.com/imincheol/odd-kit/main)
if [ "$RUN_REMOTE" = true ]; then
    WORK_REMOTE="${TMP_BASE}/clean-remote"
    mkdir -p "$WORK_REMOTE"
    pushd "$WORK_REMOTE" >/dev/null

    bash "$INSTALLER" --remote -y --name "remote-demo" --goal "Remote GitHub raw fetch verification"
    # Note: remote main still hosts pre-patch install.sh until PR/merge, so verify with patched installer
    bash "$INSTALLER" --verify
    bash "$INSTALLER" --uninstall --purge-specs -y
    [ ! -d ./.odd-kit ] || fail "Remote test uninstall failed"

    bash "$INSTALLER" --remote -y --name "remote-rerun" --goal "Remote reinstall verification"
    bash "$INSTALLER" --verify
    bash "$INSTALLER" --uninstall --purge-specs -y

    popd >/dev/null
    assert_ok "Live remote GitHub raw fetch (imincheol/odd-kit@main) install -> verify -> uninstall -> reinstall succeeds"
fi

echo ""
echo "ALL E2E TESTS PASSED (${PASS_COUNT} assertions)!"
