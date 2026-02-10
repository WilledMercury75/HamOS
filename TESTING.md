# A.HamOS Testing Guide

This document describes how to test A.HamOS components.

---

## Quick Test (Windows)

From the project root:

```powershell
.\scripts\test\run-tests.ps1
```

Validates repository structure, theme profiles, scripts, and branding. If WSL is installed, also runs the full bash test suite.

---

## Quick Test (Linux / WSL)

From the project root:

```bash
bash scripts/test/run-tests.sh
```

Runs structure validation, theme listing, apply-theme dry-run, and legacy-dispatcher dry-run.

---

## Component Tests

### 1. Theme Lister

```bash
HAMOS_PROFILES_DIR="$(pwd)/config/desktop-profiles" bash scripts/themes/list-themes.sh
```

Expected: Lists Hamilton, macOS-Inspired, Windows-Inspired, Ubuntu-Inspired.

### 2. Theme Applicator (Dry-Run)

```bash
HAMOS_PROFILES_DIR="$(pwd)/config/desktop-profiles" bash scripts/themes/apply-theme.sh hamilton --dry-run
```

Expected: No errors; backup and apply steps simulated.

### 3. Theme Applicator (Live - KDE Plasma)

On Ubuntu with KDE Plasma:

```bash
bash scripts/themes/apply-theme.sh hamilton
# or
bash scripts/themes/apply-theme.sh macos-inspired
```

Restart Plasma (Alt+F2 → plasmashell) for full effect.

### 4. Legacy Dispatcher (Dry-Run)

```bash
bash scripts/compat/legacy-dispatcher.sh --dry-run /path/to/some.exe
```

Expected: Detects Wine backend, reports runtime.

### 5. Legacy Dispatcher (Live - requires Wine)

```bash
bash scripts/compat/legacy-dispatcher.sh /path/to/windows-program.exe
```

Runs the executable via Wine in firejail (if firejail and profile are available).

### 6. Security Baseline (Dry-Run)

On Linux:

```bash
sudo bash scripts/hardening/baseline.sh --dry-run
```

### 7. Branding (Cubic chroot)

When building an ISO with Cubic:

```bash
sudo bash scripts/iso/apply-branding.sh /path/to/cubic/chroot
```

---

## Test Environment Requirements

| Test | Requirements |
|------|--------------|
| PowerShell tests | Windows, PowerShell 5+ |
| Bash tests | Bash 4+, Linux or WSL |
| Theme apply (live) | KDE Plasma |
| Legacy dispatcher (live) | Wine, firejail |
| ISO branding | Cubic, Ubuntu base |

---

## Continuous Validation

Run before commits:

```bash
# Linux/WSL
bash scripts/test/run-tests.sh

# Windows
.\scripts\test\run-tests.ps1
```
