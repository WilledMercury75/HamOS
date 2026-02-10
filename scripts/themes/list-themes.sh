#!/usr/bin/env bash
# A.HamOS Theme Lister
# Lists available theme profiles. Safe to run anywhere.
set -euo pipefail

HAMOS_PROFILES_DIR="${HAMOS_PROFILES_DIR:-$(dirname "$0")/../../config/desktop-profiles}"

main() {
    echo "A.HamOS Available Themes"
    echo "========================"
    
    if [[ ! -d "$HAMOS_PROFILES_DIR" ]]; then
        echo "Error: Profiles directory not found: $HAMOS_PROFILES_DIR" >&2
        exit 1
    fi

    for dir in "$HAMOS_PROFILES_DIR"/*/; do
        [[ -d "$dir" ]] || continue
        name=$(basename "$dir")
        layout="$dir/layout.conf"
        if [[ -f "$layout" ]]; then
            desc=$(grep -E "^theme_description=" "$layout" 2>/dev/null | cut -d= -f2- | tr -d '"' || echo "(no description)")
            echo "  - $name"
            echo "    $desc"
        fi
    done
}

main "$@"
