#!/usr/bin/env bash
# A.HamOS Reset to Hamilton (Default Theme)
# Restores the canonical A.HamOS look.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/apply-theme.sh" hamilton "$@"
