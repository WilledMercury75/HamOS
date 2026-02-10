#!/usr/bin/env bash
# A.HamOS Branding Applicator
# Applies A.HamOS branding to a Linux chroot (e.g. Cubic session).
# Usage: apply-branding.sh <chroot_path>
set -euo pipefail

CHROOT="${1:-}"
HAMOS_ROOT="${HAMOS_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}"
BRANDING_DIR="$HAMOS_ROOT/config/branding"

[[ -z "$CHROOT" ]] && { echo "Usage: $0 <chroot_path>"; exit 1; }
[[ -d "$CHROOT" ]] || { echo "Chroot not found: $CHROOT"; exit 1; }
[[ -d "$BRANDING_DIR" ]] || { echo "Branding dir not found: $BRANDING_DIR"; exit 1; }

echo "Applying A.HamOS branding to $CHROOT"

# os-release
if [[ -f "$BRANDING_DIR/os-release" ]]; then
    sudo cp "$BRANDING_DIR/os-release" "$CHROOT/etc/os-release"
    echo "  - os-release"
fi

# GRUB
if [[ -f "$BRANDING_DIR/grub-theme.txt" ]] && [[ -d "$CHROOT/boot/grub" ]]; then
    sudo mkdir -p "$CHROOT/boot/grub/themes/hamos"
    sudo cp "$BRANDING_DIR/grub-theme.txt" "$CHROOT/boot/grub/themes/hamos/theme.txt"
    echo "  - GRUB theme"
fi

echo "Branding applied."
