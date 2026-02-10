# A.HamOS Test Suite (PowerShell)
# Validates repository structure and runs tests. Use on Windows.
# Usage: .\run-tests.ps1

$ErrorActionPreference = "Stop"
$HamOSRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$Failed = 0

function Pass { param($msg) Write-Host "  [PASS] $msg" -ForegroundColor Green }
function Fail { param($msg) Write-Host "  [FAIL] $msg" -ForegroundColor Red; $script:Failed++ }

Write-Host "A.HamOS Test Suite (Windows)" -ForegroundColor Cyan
Write-Host "============================" -ForegroundColor Cyan
Write-Host ""

# 1. Structure validation
Write-Host "1. Repository structure"
$dirs = @(
    "docs/architecture", "docs/identity", "docs/threat-model", "docs/ux-themes",
    "config/desktop-profiles", "config/firejail", "config/branding", "config/apparmor",
    "scripts/themes", "scripts/compat", "scripts/iso", "scripts/hardening"
)
foreach ($dir in $dirs) {
    if (Test-Path (Join-Path $HamOSRoot $dir)) { Pass $dir } else { Fail "$dir missing" }
}

# 2. Theme profiles
Write-Host ""
Write-Host "2. Theme profiles"
$themes = @("hamilton", "macos-inspired", "windows-inspired", "ubuntu-inspired")
foreach ($theme in $themes) {
    foreach ($f in @("layout.conf", "panels.conf", "launcher.conf")) {
        $path = Join-Path $HamOSRoot "config/desktop-profiles/$theme/$f"
        if (Test-Path $path) { Pass "$theme/$f" } else { Fail "$theme/$f" }
    }
}

# 3. Scripts exist
Write-Host ""
Write-Host "3. Scripts"
$scripts = @(
    "scripts/themes/list-themes.sh", "scripts/themes/apply-theme.sh",
    "scripts/themes/reset-to-hamilton.sh", "scripts/compat/legacy-dispatcher.sh"
)
foreach ($s in $scripts) {
    if (Test-Path (Join-Path $HamOSRoot $s)) { Pass "$s" } else { Fail "$s" }
}

# 4. Branding
Write-Host ""
Write-Host "4. Branding"
$osRelease = Join-Path $HamOSRoot "config/branding/os-release"
if (Test-Path $osRelease) {
    Pass "os-release"
    $content = Get-Content $osRelease -Raw
    if ($content -match "A\.HamOS") { Pass "os-release has A.HamOS" } else { Fail "os-release content" }
} else { Fail "os-release" }

# 5. WSL full test (optional)
Write-Host ""
Write-Host "5. WSL full test (optional)"
if (Get-Command wsl -ErrorAction SilentlyContinue) {
    $drive = $HamOSRoot.Substring(0,1).ToLower()
    $wslPath = "/mnt/$drive" + ($HamOSRoot.Substring(2) -replace '\\','/')
    Write-Host "  Run manually: wsl -e bash -c `"cd $wslPath && bash scripts/test/run-tests.sh`"" -ForegroundColor Gray
    Write-Host "  [SKIP] WSL test - run manually in WSL for full bash suite" -ForegroundColor Yellow
} else {
    Write-Host "  [SKIP] WSL not found" -ForegroundColor Yellow
}

Write-Host ""
if ($Failed -eq 0) {
    Write-Host "All tests passed." -ForegroundColor Green
    exit 0
} else {
    Write-Host "$Failed test(s) failed." -ForegroundColor Red
    exit 1
}
