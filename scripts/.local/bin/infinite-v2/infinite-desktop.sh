#!/usr/bin/env bash
SPEED="${1:-1.6}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pkill -f '[i]nfinite_desktop_core.py' 2>/dev/null || true
exec python3 "$SCRIPT_DIR/infinite_desktop_core.py" "$SPEED"
