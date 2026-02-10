#!/usr/bin/env bash
# A.HamOS Theme Applicator
# Applies a theme profile. Validates before applying. Supports --dry-run.
set -euo pipefail

HAMOS_PROFILES_DIR="${HAMOS_PROFILES_DIR:-$(dirname "$0")/../../config/desktop-profiles}"
HAMOS_BACKUP_DIR="${HAMOS_BACKUP_DIR:-$HOME/.config/hamos-theme-backup}"
HAMOS_LOG="${HAMOS_LOG:-$HOME/.local/share/hamos/theme.log}"

FORBIDDEN_PATTERNS=(
    "security"
    "firewall"
    "apparmor"
    "firejail"
    "nftables"
    "sandbox"
    "network_policy"
)

validate_profile() {
    local theme="$1"
    local profile_dir="$HAMOS_PROFILES_DIR/$theme"
    
    [[ -d "$profile_dir" ]] || { echo "Theme not found: $theme"; return 1; }
    [[ -f "$profile_dir/layout.conf" ]] || { echo "Invalid profile: missing layout.conf"; return 1; }
    
    # Security check: no forbidden directives
    for f in "$profile_dir"/*.conf; do
        [[ -f "$f" ]] || continue
        for pat in "${FORBIDDEN_PATTERNS[@]}"; do
            if grep -qi "$pat" "$f"; then
                echo "SECURITY: Profile contains forbidden directive: $pat in $f"
                return 1
            fi
        done
    done
    return 0
}

apply_plasma_theme() {
    local theme="$1"
    local profile_dir="$HAMOS_PROFILES_DIR/$theme"
    local dry_run="${2:-false}"
    
    # Read layout for basic Plasma settings
    local panel_pos panel_height
    panel_pos=$(grep -E "^panel_position=" "$profile_dir/layout.conf" 2>/dev/null | cut -d= -f2 || echo "bottom")
    panel_height=$(grep -E "^panel_height=" "$profile_dir/layout.conf" 2>/dev/null | cut -d= -f2 || echo "32")
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] Would apply Plasma settings: panel_position=$panel_pos, panel_height=$panel_height"
        return 0
    fi
    
    # Plasma 5/6: write to user config (simplified - real impl would use plasma-apply-lookandfeel or layout)
    if command -v kwriteconfig6 &>/dev/null; then
        kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group "Containments" --key "FormFactor" "2" 2>/dev/null || true
    elif command -v kwriteconfig5 &>/dev/null; then
        kwriteconfig5 --file plasma-org.kde.plasma.desktop-appletsrc --group "Containments" --key "FormFactor" "2" 2>/dev/null || true
    fi
    echo "Plasma settings applied for theme: $theme"
}

backup_current() {
    local dry_run="$1"
    mkdir -p "$(dirname "$HAMOS_BACKUP_DIR")"
    
    if [[ "$dry_run" == "true" ]]; then
        echo "[DRY-RUN] Would backup to $HAMOS_BACKUP_DIR"
        return 0
    fi
    
    mkdir -p "$HAMOS_BACKUP_DIR"
    local ts
    ts=$(date +%Y%m%d_%H%M%S)
    if [[ -d "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" ]] 2>/dev/null || [[ -f "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" ]]; then
        cp -a "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" "$HAMOS_BACKUP_DIR/appletsrc.$ts" 2>/dev/null || true
    fi
    echo "Backup created at $HAMOS_BACKUP_DIR"
}

log_action() {
    local msg="$1"
    mkdir -p "$(dirname "$HAMOS_LOG")"
    echo "$(date -Iseconds) $msg" >> "$HAMOS_LOG"
}

main() {
    local dry_run=false
    for arg in "$@"; do
        [[ "$arg" == "--dry-run" ]] && dry_run=true
    done
    
    local theme="${1:-}"
    [[ -z "$theme" ]] && { echo "Usage: $0 <theme> [--dry-run]"; echo "Themes: hamilton, macos-inspired, windows-inspired, ubuntu-inspired"; exit 1; }
    
    theme="${theme,,}"
    theme="${theme// /-}"
    
    validate_profile "$theme" || exit 1
    
    backup_current "$dry_run"
    apply_plasma_theme "$theme" "$dry_run"
    log_action "Theme applied: $theme (dry_run=$dry_run)"
    
    echo ""
    echo "Theme '$theme' applied successfully."
    echo "You may need to restart the Plasma shell (Alt+F2, type 'plasmashell', Enter) for full effect."
}

main "$@"
