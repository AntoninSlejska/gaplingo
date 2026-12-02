#!/usr/bin/env bash
set -euo pipefail
export PATH="/opt/homebrew/bin:$PATH"
echo "Starting GapLingo on http://localhost:8913 (settings & local DB persist in your browser)"
exec flutter run -d web-server --web-port=8913
