#!/usr/bin/env bash
# A.HamOS Legacy Support Dispatcher
# Detects executables, selects backend (Wine/Proton), applies sandbox, logs.
# Usage: legacy-dispatcher.sh <executable> [args...]
#        legacy-dispatcher.sh --dry-run <executable>
set -euo pipefail

HAMOS_COMPAT_DIR="${HAMOS_COMPAT_DIR:-$(dirname "$0")/../..}"
HAMOS_LOG="${HAMOS_LOG:-$HOME/.local/share/hamos/legacy-dispatcher.log}"
HAMOS_FIREJAIL_PROFILE="${HAMOS_FIREJAIL_PROFILE:-$HAMOS_COMPAT_DIR/config/firejail/legacy-app.profile}"

log() {
    mkdir -p "$(dirname "$HAMOS_LOG")"
    echo "$(date -Iseconds) $*" >> "$HAMOS_LOG"
}

detect_backend() {
    local exe="$1"
    local ext="${exe##*.}"
    local magic
    
    # Extension heuristic
    case "${ext,,}" in
        exe|msi) echo "wine"; return ;;
        bat|cmd) echo "wine"; return ;;
    esac
    
    # PE magic
    if [[ -f "$exe" ]] && [[ $(stat -c%s "$exe" 2>/dev/null || stat -f%z "$exe" 2>/dev/null) -ge 2 ]]; then
        magic=$(xxd -l 2 -p "$exe" 2>/dev/null || echo "")
        if [[ "$magic" == "4d5a" ]]; then
            echo "wine"
            return
        fi
    fi
    
    echo "unknown"
}

select_runtime() {
    local backend="$1"
    
    case "$backend" in
        wine)
            if command -v wine64 &>/dev/null; then echo "wine64"; return; fi
            if command -v wine &>/dev/null; then echo "wine"; return; fi
            if command -v proton &>/dev/null; then echo "proton"; return; fi
            echo "none"
            ;;
        *)
            echo "none"
            ;;
    esac
}

run_sandboxed() {
    local runtime="$1"
    shift
    local exe="$1"
    shift
    local args=("$@")
    local dry_run="${DRY_RUN:-false}"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] Would execute: $runtime $exe ${args[*]}"
        echo "[DRY-RUN] With firejail profile: $HAMOS_FIREJAIL_PROFILE"
        return 0
    fi
    
    if [[ -f "$HAMOS_FIREJAIL_PROFILE" ]] && command -v firejail &>/dev/null; then
        log "Launching sandboxed: $runtime $exe"
        exec firejail --profile="$HAMOS_FIREJAIL_PROFILE" --net=none -- "$runtime" "$exe" "${args[@]}"
    else
        log "WARNING: firejail or profile not found, running without sandbox"
        exec "$runtime" "$exe" "${args[@]}"
    fi
}

main() {
    local dry_run=false
    local exe=""
    local args=()
    
    for arg in "$@"; do
        if [[ "$arg" == "--dry-run" ]]; then
            dry_run=true
        elif [[ -z "$exe" ]] && [[ -f "$arg" ]] || [[ "$arg" == *.exe ]]; then
            exe="$arg"
        elif [[ -n "$exe" ]]; then
            args+=("$arg")
        fi
    done
    
    # Handle --dry-run <exe> form
    if [[ "$dry_run" == "true" ]] && [[ -z "$exe" ]] && [[ $# -ge 2 ]]; then
        exe="${*: -1}"
    fi
    
    [[ -z "$exe" ]] && {
        echo "Usage: $0 [--dry-run] <executable> [args...]"
        echo "Detects Windows executables and runs them via Wine/Proton in firejail sandbox."
        exit 1
    }
    
    [[ -f "$exe" ]] || { echo "File not found: $exe"; exit 1; }
    
    DRY_RUN="$dry_run" backend=$(detect_backend "$exe")
    runtime=$(select_runtime "$backend")
    
    log "Detected: $exe -> backend=$backend runtime=$runtime"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "Detected backend: $backend"
        echo "Selected runtime: $runtime"
        echo "[DRY-RUN] Would run with sandbox"
        exit 0
    fi
    
    if [[ "$runtime" == "none" ]]; then
        echo "No Wine/Proton found. Install: sudo apt install wine wine64"
        exit 1
    fi
    
    run_sandboxed "$runtime" "$exe" "${args[@]}"
}

main "$@"
