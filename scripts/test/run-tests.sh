#!/usr/bin/env bash
# A.HamOS Test Suite
# Validates structure and runs component tests. Safe to run on Linux/WSL.
# Usage: ./run-tests.sh [--all]
set -euo pipefail

HAMOS_ROOT="${HAMOS_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}"
FAILED=0

pass() { echo "  [PASS] $*"; }
fail() { echo "  [FAIL] $*"; FAILED=$((FAILED+1)); }

echo "A.HamOS Test Suite"
echo "=================="
echo ""

# 1. Structure validation
echo "1. Repository structure"
for dir in docs/architecture docs/identity docs/threat-model docs/ux-themes config/desktop-profiles config/firejail config/branding config/apparmor scripts/themes scripts/compat scripts/iso scripts/hardening; do
    [[ -d "$HAMOS_ROOT/$dir" ]] && pass "$dir" || fail "$dir missing"
done

# 2. Theme profiles
echo ""
echo "2. Theme profiles"
for theme in hamilton macos-inspired windows-inspired ubuntu-inspired; do
    for f in layout.conf panels.conf launcher.conf; do
        [[ -f "$HAMOS_ROOT/config/desktop-profiles/$theme/$f" ]] && pass "$theme/$f" || fail "$theme/$f"
    done
done

# 3. Scripts executable and runnable
echo ""
echo "3. Scripts"
for script in scripts/themes/list-themes.sh scripts/themes/apply-theme.sh scripts/themes/reset-to-hamilton.sh scripts/compat/legacy-dispatcher.sh; do
    [[ -f "$HAMOS_ROOT/$script" ]] && pass "$script exists" || fail "$script"
    if [[ -f "$HAMOS_ROOT/$script" ]]; then
        bash -n "$HAMOS_ROOT/$script" 2>/dev/null && pass "$script syntax OK" || fail "$script syntax error"
    fi
done

# 4. list-themes output
echo ""
echo "4. list-themes output"
OUT=$(cd "$HAMOS_ROOT" && HAMOS_PROFILES_DIR="$HAMOS_ROOT/config/desktop-profiles" bash scripts/themes/list-themes.sh 2>&1)
[[ "$OUT" == *"Hamilton"* ]] && pass "Hamilton listed" || fail "Hamilton not in output"
[[ "$OUT" == *"macOS-Inspired"* ]] && pass "macOS-Inspired listed" || fail "macOS-Inspired not in output"

# 5. apply-theme dry-run
echo ""
echo "5. apply-theme --dry-run"
OUT=$(cd "$HAMOS_ROOT" && HAMOS_PROFILES_DIR="$HAMOS_ROOT/config/desktop-profiles" bash scripts/themes/apply-theme.sh hamilton --dry-run 2>&1)
[[ "$OUT" == *"DRY-RUN"* ]] || [[ "$OUT" == *"applied"* ]] && pass "apply-theme dry-run runs" || fail "apply-theme dry-run: $OUT"

# 6. legacy-dispatcher dry-run
echo ""
echo "6. legacy-dispatcher --dry-run"
# Create a fake .exe for testing
FAKE_EXE=$(mktemp -u).exe
touch "$FAKE_EXE" 2>/dev/null || FAKE_EXE="/tmp/hamos-test.exe"
touch "$FAKE_EXE" 2>/dev/null || true
if [[ -f "$FAKE_EXE" ]]; then
    OUT=$(cd "$HAMOS_ROOT" && bash scripts/compat/legacy-dispatcher.sh --dry-run "$FAKE_EXE" 2>&1)
    rm -f "$FAKE_EXE"
    [[ "$OUT" == *"Detected"* ]] || [[ "$OUT" == *"DRY-RUN"* ]] || [[ "$OUT" == *"backend"* ]] && pass "legacy-dispatcher dry-run runs" || fail "legacy-dispatcher: $OUT"
else
    pass "legacy-dispatcher (skipped - no temp file)"
fi

# 7. Branding files
echo ""
echo "7. Branding"
[[ -f "$HAMOS_ROOT/config/branding/os-release" ]] && pass "os-release" || fail "os-release"
grep -q "A.HamOS" "$HAMOS_ROOT/config/branding/os-release" 2>/dev/null && pass "os-release has A.HamOS" || fail "os-release content"

echo ""
if [[ $FAILED -eq 0 ]]; then
    echo "All tests passed."
    exit 0
else
    echo "$FAILED test(s) failed."
    exit 1
fi
