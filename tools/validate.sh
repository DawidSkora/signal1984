#!/usr/bin/env bash
# Single source of truth for "is the project healthy?". Agents run this before claiming done.
#   tools/validate.sh            static checks + Godot import/parse + GUT tests (when available)
#   tools/validate.sh --static   static checks only (fast, no Godot needed)
# Godot binary: $GODOT, else `godot4`, else `godot` on PATH.
set -uo pipefail
cd "$(dirname "$0")/.."
status=0

echo "== static checks"
python3 tools/checks/check_project.py || status=1

if command -v gdlint >/dev/null 2>&1; then
  echo "== gdlint"
  gdlint src tests || status=1
fi

[[ "${1:-}" == "--static" ]] && exit $status

GODOT_BIN="${GODOT:-$(command -v godot4 || command -v godot || true)}"
if [[ -z "$GODOT_BIN" ]]; then
  echo "WARN  Godot binary not found (set GODOT=/path/to/godot) - skipping engine checks"
  exit $status
fi

echo "== godot import + script parse ($GODOT_BIN)"
log="$(mktemp)"
timeout 300 "$GODOT_BIN" --headless --xr-mode off --path . --editor --quit >"$log" 2>&1
if grep -E "SCRIPT ERROR|Parse Error|Failed to load script|ERROR: .*\.(gd|tscn|tres)" "$log"; then
  status=1
else
  echo "no script/resource errors"
fi
rm -f "$log"

if [[ -f addons/gut/gut_cmdln.gd ]]; then
  echo "== GUT unit tests"
  timeout 300 "$GODOT_BIN" --headless --xr-mode off --path . -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json -gexit || status=1
else
  echo "WARN  GUT not installed - skipping unit tests"
fi

exit $status
