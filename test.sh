#!/usr/bin/env bash
# Runs the rule tests, the simulation and a playthrough of the real scene at the same time.
#   ./test.sh [project folder]
set -euo pipefail
project="$(realpath "${1:-$(dirname "$0")}")"
GODOT="${GODOT:-$HOME/.local/bin/godot}"
logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT

# Godot can exit with 0 after a script error, so also require the final line.
run() {
	timeout 120 "$GODOT" --headless --path "$project" --script "res://tests/$1.gd" >"$logs/$1" 2>&1 &&
		grep -q "^$2\$" "$logs/$1" && ! grep -q "SCRIPT ERROR" "$logs/$1"
}

run run_tests "TESTS PASSED" & tests=$!
run run_simulation "SIMULATION PASSED" & simulation=$!
run run_playthrough "PLAYTHROUGH PASSED" & playthrough=$!
status=0
wait "$tests" || status=1
wait "$simulation" || status=1
wait "$playthrough" || status=1
cat "$logs/run_tests" "$logs/run_simulation" "$logs/run_playthrough"
(( status == 0 )) || echo "FOUT: tests mislukt" >&2
exit "$status"
