#!/usr/bin/env bash
# A.HamOS Security Baseline
# Applies hardening settings. Run as root on Ubuntu.
# Usage: sudo ./baseline.sh [--dry-run]
set -euo pipefail

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

run() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY-RUN] $*"
    else
        "$@"
    fi
}

echo "A.HamOS Security Baseline"
echo "========================"

# sysctl hardening
if [[ -f /etc/sysctl.d/99-hamos.conf ]]; then
    echo "sysctl config already present"
else
    run tee /etc/sysctl.d/99-hamos.conf << 'EOF'
# A.HamOS kernel hardening
kernel.kptr_restrict = 2
kernel.dmesg_restrict = 1
kernel.yama.ptrace_scope = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
EOF
    echo "  - sysctl config created"
fi

# Ensure AppArmor is enforcing
if [[ -f /sys/kernel/security/apparmor/profile ]]; then
    run aa-enforce /etc/apparmor.d/* 2>/dev/null || true
    echo "  - AppArmor enforcing"
fi

echo "Baseline applied. Reboot recommended for full effect."
