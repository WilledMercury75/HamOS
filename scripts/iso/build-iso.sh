#!/usr/bin/env bash
# A.HamOS ISO Build Script
# Uses live-build to create a custom Ubuntu 24.04 Noble ISO with A.HamOS branding.
# Must run on Ubuntu/Debian (or WSL with Ubuntu).
# Usage: sudo ./build-iso.sh
set -eu

HAMOS_ROOT="${HAMOS_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}"
# Build in a path with NO SPACES (live-build fails on paths like "Srijeel Mohapatra")
LB_BUILD_DIR="${LB_BUILD_DIR:-/tmp/hamos-iso-build}"
LIVE_CONFIG="$HAMOS_ROOT/scripts/iso/live-build-config"
OUTPUT_DIR="${OUTPUT_DIR:-$HAMOS_ROOT/output}"

echo "A.HamOS ISO Build"
echo "================"
echo "HamOS root: $HAMOS_ROOT"
echo "Build dir:  $LB_BUILD_DIR (no spaces - required by live-build)"
echo ""

# Check for root (lb build needs root for debootstrap, etc.)
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (sudo ./build-iso.sh)" >&2
   exit 1
fi

# Detect Ubuntu/Debian
if ! command -v apt-get &>/dev/null; then
   echo "Error: apt-get not found. Run on Ubuntu or Debian (or WSL Ubuntu)." >&2
   exit 1
fi

# Install live-build and deps
echo "1. Installing live-build and dependencies..."
apt-get update
# live-build is in universe - ensure it's enabled
apt-get install -y software-properties-common 2>/dev/null || true
add-apt-repository -y universe 2>/dev/null || true
apt-get update
apt-get install -y live-build debootstrap squashfs-tools xorriso mtools
apt-get install -y grub-pc-bin grub-efi-amd64-bin isolinux syslinux-efi 2>/dev/null || \
apt-get install -y grub2-common grub-pc-bin grub-efi-amd64-bin 2>/dev/null || true

# Ensure live-build is available
export PATH="/usr/bin:$PATH"
if ! command -v lb &>/dev/null; then
   echo "Error: live-build (lb) not found after install." >&2
   echo "Try manually: sudo apt update && sudo apt install -y live-build" >&2
   echo "Then check: which lb" >&2
   dpkg -l live-build 2>/dev/null || true
   exit 1
fi

# Create build directory (must not contain spaces)
echo ""
echo "2. Setting up build directory..."
mkdir -p "$LB_BUILD_DIR"
cd "$LB_BUILD_DIR"

# Copy live-build config
echo ""
echo "3. Deploying live-build config..."
rm -rf config auto
cp -r "$LIVE_CONFIG/config" .
cp -r "$LIVE_CONFIG/auto" .

# Ensure os-release in includes (canonical copy from branding)
mkdir -p config/includes.chroot_after_packages/etc
cp "$HAMOS_ROOT/config/branding/os-release" config/includes.chroot_after_packages/etc/os-release

# Make hooks and auto/config executable; fix line endings for WSL
chmod +x config/hooks/normal/*.hook.chroot 2>/dev/null || true
chmod +x auto/config
sed -i 's/\r$//' auto/config 2>/dev/null || true

# Run lb config
echo ""
echo "4. Running lb config..."
lb config

# Run lb build
echo ""
echo "5. Building ISO (this may take 30-60+ minutes)..."
mkdir -p "$OUTPUT_DIR"
lb build 2>&1 | tee "$OUTPUT_DIR/build.log" || {
   echo "Build failed. See $OUTPUT_DIR/build.log" >&2
   exit 1
}

# Copy output to project output dir (may contain spaces)
ISO=$(ls -1 live-image-*.hybrid.iso 2>/dev/null | head -1)
if [[ -n "$ISO" ]] && [[ -f "$ISO" ]]; then
   cp "$ISO" "$OUTPUT_DIR/amos-live-amd64.iso"
   echo ""
   echo "Done! ISO: $OUTPUT_DIR/amos-live-amd64.iso"
   ls -la "$OUTPUT_DIR/amos-live-amd64.iso"
else
   echo "ISO not found. Check build log." >&2
   exit 1
fi
