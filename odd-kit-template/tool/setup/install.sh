#!/usr/bin/env bash
set -euo pipefail

# ODD Kit Installer & Lifecycle CLI (v2.1.0)
# Repository: https://github.com/imincheol/odd-kit
# License: MIT

ODDKIT_VERSION="v2.1.0"
DEFAULT_REPO_OWNER="imincheol"
DEFAULT_REPO_NAME="odd-kit"
DEFAULT_REF="${ODD_KIT_REF:-main}"
REPO_URL="${ODD_KIT_REPO_URL:-https://raw.githubusercontent.com/${DEFAULT_REPO_OWNER}/${DEFAULT_REPO_NAME}/${DEFAULT_REF}}"
TEMPLATE_SUBDIR="odd-kit-template"
CONFIG_FILENAME=".odd-kit-config"

# CLI option state
MODE="install"
NON_INTERACTIVE=false
FORCE_REMOTE=false
PURGE_SPECS=false
LOCAL_SOURCE=""
CLI_PROJECT_NAME=""
CLI_PROJECT_GOAL=""
CLI_ODDKIT_DIR=""
CLI_SPECS_DIR=""

# Runtime config variables
ODDKIT_PROJECT_NAME=""
ODDKIT_PROJECT_GOAL=""
ODDKIT_DIR=".odd-kit"
ODDKIT_SPECS_DIR="docs/specs"
ODDKIT_PROMPT_NAME=""
IS_UPDATE=false

usage() {
    cat <<EOF
ODD Kit Installer (${ODDKIT_VERSION})

Usage:
  install.sh [options]

Modes:
  (default)                 Install or update ODD Kit in the current directory
  --verify                  Verify an existing ODD Kit installation
  --uninstall               Remove ODD Kit files from the current directory
  --version                 Print installer version
  -h, --help                Show this help message

Options:
  --name <name>             Project name (default: current directory name)
  --goal <goal>             Short project goal description
  --dir <path>              ODD Kit workspace directory (default: .odd-kit)
  --specs-dir <path>        Specs directory (default: docs/specs)
  --source <path>           Local odd-kit-template directory to copy from
  --repo-url <url>          Override GitHub raw base URL
  --ref <ref>               Git branch or tag for remote fetch (default: main)
  --remote                  Force remote fetch even if ./odd-kit-template exists
  --purge-specs             With --uninstall, also remove docs/specs/README.md if present
  -y, --yes, --non-interactive
                            Run without interactive prompts (safe for CI / pipes)

Examples:
  # Quick remote install (interactive if TTY available)
  curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash

  # Non-interactive install for scripts / CI
  curl -fsSL https://raw.githubusercontent.com/imincheol/odd-kit/main/odd-kit-template/tool/setup/install.sh | bash -s -- -y --name my-app --goal "Build reliable AI workflows"

  # Verify or cleanly uninstall
  ./.odd-kit/setup/install.sh --verify
  ./.odd-kit/setup/install.sh --uninstall -y
EOF
}

die() {
    echo "Error: $*" >&2
    exit 1
}

validate_safe_rel_path() {
    local target="$1"
    local label="$2"
    [ -n "$target" ] || die "${label} cannot be empty."
    case "$target" in
        /*|.|..|./|../*|*/..|*/../*|~*)
            die "Unsafe ${label} path '${target}'. Must be a clean relative path inside the project."
            ;;
    esac
}

parse_args() {
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --verify)
                MODE="verify"
                ;;
            --uninstall)
                MODE="uninstall"
                ;;
            --version)
                echo "odd-kit ${ODDKIT_VERSION}"
                exit 0
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            -y|--yes|--non-interactive)
                NON_INTERACTIVE=true
                ;;
            --remote)
                FORCE_REMOTE=true
                ;;
            --purge-specs)
                PURGE_SPECS=true
                ;;
            --name)
                [ "$#" -ge 2 ] || die "--name requires a value"
                CLI_PROJECT_NAME="$2"
                shift
                ;;
            --goal)
                [ "$#" -ge 2 ] || die "--goal requires a value"
                CLI_PROJECT_GOAL="$2"
                shift
                ;;
            --dir)
                [ "$#" -ge 2 ] || die "--dir requires a value"
                CLI_ODDKIT_DIR="$2"
                shift
                ;;
            --specs-dir)
                [ "$#" -ge 2 ] || die "--specs-dir requires a value"
                CLI_SPECS_DIR="$2"
                shift
                ;;
            --source)
                [ "$#" -ge 2 ] || die "--source requires a value"
                LOCAL_SOURCE="$2"
                shift
                ;;
            --repo-url)
                [ "$#" -ge 2 ] || die "--repo-url requires a value"
                REPO_URL="${2%/}"
                shift
                ;;
            --ref)
                [ "$#" -ge 2 ] || die "--ref requires a value"
                DEFAULT_REF="$2"
                REPO_URL="https://raw.githubusercontent.com/${DEFAULT_REPO_OWNER}/${DEFAULT_REPO_NAME}/${DEFAULT_REF}"
                shift
                ;;
            *)
                die "Unknown option: $1 (use --help for usage)"
                ;;
        esac
        shift
    done
}

# Portable, literal string replacement (works identically on macOS BSD awk and GNU awk)
replace_token_in_file() {
    local file="$1"
    local token="$2"
    local value="$3"
    local tmp_file
    tmp_file="$(mktemp "${file}.tmp.XXXXXX")"
    ODD_TOK="$token" ODD_VAL="$value" awk '
    BEGIN {
        tok = ENVIRON["ODD_TOK"]
        val = ENVIRON["ODD_VAL"]
        toklen = length(tok)
    }
    {
        out = ""
        line = $0
        while (toklen > 0 && (pos = index(line, tok)) > 0) {
            out = out substr(line, 1, pos - 1) val
            line = substr(line, pos + toklen)
        }
        print out line
    }' "$file" > "$tmp_file"
    mv "$tmp_file" "$file"
}

load_config() {
    local cfg_dir="${CLI_ODDKIT_DIR:-$ODDKIT_DIR}"
    local cfg_file="${cfg_dir}/${CONFIG_FILENAME}"
    if [ -f "$cfg_file" ]; then
        # shellcheck disable=SC1090
        source "$cfg_file"
        IS_UPDATE=true
    else
        IS_UPDATE=false
    fi

    # Apply CLI overrides if explicitly given
    if [ -n "$CLI_ODDKIT_DIR" ]; then
        ODDKIT_DIR="$CLI_ODDKIT_DIR"
    fi
    if [ -n "$CLI_SPECS_DIR" ]; then
        ODDKIT_SPECS_DIR="$CLI_SPECS_DIR"
    fi
    if [ -n "$CLI_PROJECT_NAME" ]; then
        ODDKIT_PROJECT_NAME="$CLI_PROJECT_NAME"
    fi
    if [ -n "$CLI_PROJECT_GOAL" ]; then
        ODDKIT_PROJECT_GOAL="$CLI_PROJECT_GOAL"
    fi
}

prompt_tty() {
    local prompt_text="$1"
    local default_val="$2"
    local reply=""
    if [ "$NON_INTERACTIVE" = false ] && [ -r /dev/tty ] && [ -w /dev/tty ]; then
        printf "%s" "$prompt_text" > /dev/tty
        IFS= read -r reply < /dev/tty || reply=""
    fi
    if [ -z "$reply" ]; then
        printf "%s" "$default_val"
    else
        printf "%s" "$reply"
    fi
}

interactive_setup() {
    local default_name
    default_name="$(basename "$PWD")"

    if [ "$IS_UPDATE" = false ]; then
        echo "ODD Kit Setup (${ODDKIT_VERSION})"
        if [ -z "$ODDKIT_PROJECT_NAME" ]; then
            ODDKIT_PROJECT_NAME="$(prompt_tty "Project Name [${default_name}]: " "$default_name")"
        fi
        if [ -z "$ODDKIT_PROJECT_GOAL" ]; then
            ODDKIT_PROJECT_GOAL="$(prompt_tty "Project Goal [Order-driven context management]: " "Order-driven context management")"
        fi
    else
        echo "ODD Kit Update (${ODDKIT_VERSION}) for '${ODDKIT_PROJECT_NAME:-$default_name}'"
        ODDKIT_PROJECT_NAME="${ODDKIT_PROJECT_NAME:-$default_name}"
        ODDKIT_PROJECT_GOAL="${ODDKIT_PROJECT_GOAL:-Order-driven context management}"
    fi

    ODDKIT_DIR="${ODDKIT_DIR:-.odd-kit}"
    ODDKIT_SPECS_DIR="${ODDKIT_SPECS_DIR:-docs/specs}"
    ODDKIT_PROMPT_NAME="ODD-KIT-PROMPT-${ODDKIT_PROJECT_NAME}.md"

    validate_safe_rel_path "$ODDKIT_DIR" "ODD Kit directory"
    validate_safe_rel_path "$ODDKIT_SPECS_DIR" "Specs directory"
}

save_config() {
    mkdir -p "$ODDKIT_DIR"
    local cfg_file="${ODDKIT_DIR}/${CONFIG_FILENAME}"
    local tmp_file
    tmp_file="$(mktemp "${cfg_file}.tmp.XXXXXX")"
    {
        printf 'ODDKIT_PROJECT_NAME=%q\n' "$ODDKIT_PROJECT_NAME"
        printf 'ODDKIT_PROJECT_GOAL=%q\n' "$ODDKIT_PROJECT_GOAL"
        printf 'ODDKIT_DIR=%q\n' "$ODDKIT_DIR"
        printf 'ODDKIT_SPECS_DIR=%q\n' "$ODDKIT_SPECS_DIR"
        printf 'ODDKIT_PROMPT_NAME=%q\n' "$ODDKIT_PROMPT_NAME"
        printf 'ODDKIT_VERSION=%q\n' "$ODDKIT_VERSION"
    } > "$tmp_file"
    mv "$tmp_file" "$cfg_file"
}

resolve_source_dir() {
    if [ -n "$LOCAL_SOURCE" ]; then
        [ -d "$LOCAL_SOURCE" ] || die "Specified --source directory not found: $LOCAL_SOURCE"
        [ -f "$LOCAL_SOURCE/odd/ODD-KIT-PROMPT-TEMPLATE.md" ] || die "Invalid --source directory (missing odd/ODD-KIT-PROMPT-TEMPLATE.md): $LOCAL_SOURCE"
        return 0
    fi
    if [ "$FORCE_REMOTE" = false ] && [ -f "./${TEMPLATE_SUBDIR}/odd/ODD-KIT-PROMPT-TEMPLATE.md" ]; then
        LOCAL_SOURCE="./${TEMPLATE_SUBDIR}"
    fi
}

fetch_system_file() {
    local local_path="$1"
    local template_rel_path="$2"
    local force_update="$3"

    if [ "$force_update" != "true" ] && [ -f "$local_path" ]; then
        echo "  [keep]   ${local_path}"
        return 0
    fi

    mkdir -p "$(dirname "$local_path")"
    local tmp_file
    tmp_file="$(mktemp "${local_path}.tmp.XXXXXX")"

    if [ -n "$LOCAL_SOURCE" ]; then
        local src_file="${LOCAL_SOURCE}/${template_rel_path}"
        if [ ! -f "$src_file" ]; then
            rm -f "$tmp_file"
            die "Local template file missing: ${src_file}"
        fi
        cp "$src_file" "$tmp_file"
    else
        local remote_url="${REPO_URL}/${TEMPLATE_SUBDIR}/${template_rel_path}"
        if ! curl -fsSL "${remote_url}?t=$(date +%s)" -o "$tmp_file"; then
            rm -f "$tmp_file"
            die "Failed to fetch ${remote_url} (HTTP error or network failure)"
        fi
        if [ ! -s "$tmp_file" ]; then
            rm -f "$tmp_file"
            die "Downloaded empty file from ${remote_url}"
        fi
    fi

    mv "$tmp_file" "$local_path"
    echo "  [sync]   ${local_path}"
}

run_install() {
    load_config
    resolve_source_dir
    interactive_setup
    save_config

    if [ -n "$LOCAL_SOURCE" ]; then
        echo "Source: local (${LOCAL_SOURCE})"
    else
        echo "Source: remote (${REPO_URL}/${TEMPLATE_SUBDIR})"
    fi

    # 1. Sync core ODD template files
    fetch_system_file "$ODDKIT_DIR/$ODDKIT_PROMPT_NAME" "odd/ODD-KIT-PROMPT-TEMPLATE.md" true
    fetch_system_file "$ODDKIT_DIR/tasks/template/order-template.md" "odd/tasks/template/order-template.md" true
    fetch_system_file "$ODDKIT_DIR/tasks/template/report-template.md" "odd/tasks/template/report-template.md" true
    fetch_system_file "$ODDKIT_DIR/tasks/template/workinglog-template.md" "odd/tasks/template/workinglog-template.md" true
    fetch_system_file "$ODDKIT_DIR/tasks/roadmap.md" "odd/tasks/roadmap-template.md" false
    fetch_system_file "$ODDKIT_DIR/memory/cells/tech/odd-kit-system-v200.md" "odd/memory/cells/tech/odd-kit-system-v200.md" true
    fetch_system_file "$ODDKIT_DIR/memory/template/history-template.md" "odd/memory/template/history-template.md" true
    fetch_system_file "$ODDKIT_DIR/memory/template/summary-template.md" "odd/memory/template/summary-template.md" true
    fetch_system_file "$ODDKIT_DIR/history/README.md" "odd/history/README.md" false

    # 2. Sync setup tools & docs templates
    fetch_system_file "$ODDKIT_DIR/setup/ODD-KIT-INIT.md" "tool/setup/ODD-KIT-INIT-TEMPLATE.md" true
    fetch_system_file "$ODDKIT_DIR/setup/ODD-KIT-MIGRATION.md" "tool/setup/ODD-KIT-MIGRATION-TEMPLATE.md" true
    fetch_system_file "$ODDKIT_DIR/setup/install.sh" "tool/setup/install.sh" true
    fetch_system_file "$ODDKIT_SPECS_DIR/README.md" "tool/setup/SPECS-README-TEMPLATE.md" false

    # 3. Ensure standard directory tree
    mkdir -p "$ODDKIT_DIR"/memory/{core,cells/{domain,tech},template}
    mkdir -p "$ODDKIT_DIR"/tasks/active
    mkdir -p "$ODDKIT_DIR"/history/tasks/"$(date +"%Y/%m")"
    mkdir -p "$ODDKIT_SPECS_DIR"

    # 4. Substitute setup-time placeholders (portable macOS + Linux)
    local md_file
    while IFS= read -r -d '' md_file; do
        replace_token_in_file "$md_file" "{{PROJECT-NAME}}" "$ODDKIT_PROJECT_NAME"
        replace_token_in_file "$md_file" "{{PROJECT}}" "$ODDKIT_PROJECT_NAME"
        replace_token_in_file "$md_file" "{{PROJECT-GOAL}}" "$ODDKIT_PROJECT_GOAL"
        replace_token_in_file "$md_file" "{{ODD-KIT-PROMPT-NAME}}" "$ODDKIT_PROMPT_NAME"
        replace_token_in_file "$md_file" "{{ODD-KIT-DIR}}" "$ODDKIT_DIR"
        replace_token_in_file "$md_file" "{{SPECS-DIR}}" "$ODDKIT_SPECS_DIR"
    done < <(find "$ODDKIT_DIR" -type f -name "*.md" -print0)

    if [ -f "$ODDKIT_DIR/tasks/roadmap.md" ]; then
        replace_token_in_file "$ODDKIT_DIR/tasks/roadmap.md" "{{YYYY-MM-DD}}" "$(date +"%Y-%m-%d")"
    fi

    if [ -f "$ODDKIT_SPECS_DIR/README.md" ]; then
        replace_token_in_file "$ODDKIT_SPECS_DIR/README.md" "{{ODD-KIT-DIR}}" "$ODDKIT_DIR"
        replace_token_in_file "$ODDKIT_SPECS_DIR/README.md" "{{PROJECT-NAME}}" "$ODDKIT_PROJECT_NAME"
    fi

    chmod +x "$ODDKIT_DIR/setup/install.sh"

    local next_guide="ODD-KIT-INIT.md"
    if [ "$IS_UPDATE" = true ]; then
        next_guide="ODD-KIT-MIGRATION.md"
    fi

    echo ""
    echo "ODD Kit (${ODDKIT_PROJECT_NAME}) is ready! (${ODDKIT_VERSION})"
    echo "  Boot Loader : ${ODDKIT_DIR}/${ODDKIT_PROMPT_NAME}"
    echo "  Setup Guide : ${ODDKIT_DIR}/setup/${next_guide}"
    echo "  Specs Dir   : ${ODDKIT_SPECS_DIR}"
    echo "  Verify      : ./${ODDKIT_DIR}/setup/install.sh --verify"
}

run_verify() {
    load_config
    [ "$IS_UPDATE" = true ] || die "No ODD Kit installation found at '${ODDKIT_DIR}/${CONFIG_FILENAME}'."

    local failures=0
    local required_files=(
        "${ODDKIT_DIR}/${CONFIG_FILENAME}"
        "${ODDKIT_DIR}/${ODDKIT_PROMPT_NAME}"
        "${ODDKIT_DIR}/tasks/roadmap.md"
        "${ODDKIT_DIR}/tasks/template/order-template.md"
        "${ODDKIT_DIR}/tasks/template/report-template.md"
        "${ODDKIT_DIR}/tasks/template/workinglog-template.md"
        "${ODDKIT_DIR}/memory/cells/tech/odd-kit-system-v200.md"
        "${ODDKIT_DIR}/memory/template/history-template.md"
        "${ODDKIT_DIR}/memory/template/summary-template.md"
        "${ODDKIT_DIR}/history/README.md"
        "${ODDKIT_DIR}/setup/ODD-KIT-INIT.md"
        "${ODDKIT_DIR}/setup/ODD-KIT-MIGRATION.md"
        "${ODDKIT_DIR}/setup/install.sh"
        "${ODDKIT_SPECS_DIR}/README.md"
    )

    for f in "${required_files[@]}"; do
        if [ ! -s "$f" ]; then
            echo "  [FAIL] Missing or empty: $f" >&2
            failures=$((failures + 1))
        elif [ "$(head -n 1 "$f" 2>/dev/null || true)" = "404: Not Found" ]; then
            echo "  [FAIL] Corrupted (404 content): $f" >&2
            failures=$((failures + 1))
        fi
    done

    if [ ! -x "${ODDKIT_DIR}/setup/install.sh" ]; then
        echo "  [FAIL] Not executable: ${ODDKIT_DIR}/setup/install.sh" >&2
        failures=$((failures + 1))
    fi

    # Check unresolved setup-time placeholders
    local setup_tokens=("{{PROJECT-NAME}}" "{{PROJECT-GOAL}}" "{{ODD-KIT-PROMPT-NAME}}" "{{ODD-KIT-DIR}}" "{{SPECS-DIR}}")
    local tok
    for tok in "${setup_tokens[@]}"; do
        if grep -rnF --include="*.md" "$tok" "$ODDKIT_DIR" "$ODDKIT_SPECS_DIR" >/dev/null 2>&1; then
            echo "  [FAIL] Unresolved setup placeholder '${tok}' found in Markdown files" >&2
            failures=$((failures + 1))
        fi
    done

    if [ "$failures" -gt 0 ]; then
        die "Verification failed with ${failures} error(s)."
    fi

    echo "ODD Kit verification passed: ${ODDKIT_PROJECT_NAME} (${ODDKIT_VERSION}, ${#required_files[@]} files checked, 0 errors)."
}

run_uninstall() {
    load_config
    validate_safe_rel_path "$ODDKIT_DIR" "ODD Kit directory"
    validate_safe_rel_path "$ODDKIT_SPECS_DIR" "Specs directory"

    if [ ! -d "$ODDKIT_DIR" ]; then
        echo "Nothing to uninstall: '${ODDKIT_DIR}' does not exist."
        return 0
    fi

    if [ "$NON_INTERACTIVE" = false ]; then
        local confirm
        confirm="$(prompt_tty "Remove '${ODDKIT_DIR}'? [y/N]: " "n")"
        case "$confirm" in
            y|Y|yes|YES) ;;
            *)
                echo "Uninstall cancelled."
                return 0
                ;;
        esac
    fi

    rm -rf "$ODDKIT_DIR"
    echo "Removed '${ODDKIT_DIR}'."

    if [ "$PURGE_SPECS" = true ]; then
        if [ -f "${ODDKIT_SPECS_DIR}/README.md" ]; then
            rm -f "${ODDKIT_SPECS_DIR}/README.md"
            echo "Removed '${ODDKIT_SPECS_DIR}/README.md'."
        fi
        # Remove empty specs directories only if empty
        rmdir "$ODDKIT_SPECS_DIR" 2>/dev/null || true
        rmdir "$(dirname "$ODDKIT_SPECS_DIR")" 2>/dev/null || true
    else
        echo "Preserved '${ODDKIT_SPECS_DIR}' (pass --purge-specs to also remove its generated README)."
    fi
}

main() {
    parse_args "$@"
    case "$MODE" in
        install)   run_install ;;
        verify)    run_verify ;;
        uninstall) run_uninstall ;;
        *)         die "Unknown mode: $MODE" ;;
    esac
}

main "$@"
