#!/usr/bin/env bash
# Runs the rule tests, the simulation and two playthroughs of the real scene at the same time.
#   ./test.sh [project folder]
set -euo pipefail
project="$(realpath "${1:-$(dirname "$0")}")"
GODOT="${GODOT:-$HOME/.local/bin/godot}"
logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT

# Godot can exit with 0 after a script error, so also require the final line.
#   run NAME SCRIPT FINAL_LINE [ARGUMENT]
run() {
	timeout 120 "$GODOT" --headless --path "$project" --script "res://tests/$2.gd" -- "${@:4}" >"$logs/$1" 2>&1 &&
		grep -q "^$3\$" "$logs/$1" && ! grep -q "SCRIPT ERROR" "$logs/$1"
}

names=(rules simulation together computer)
run rules run_tests "TESTS PASSED" & jobs=($!)
run simulation run_simulation "SIMULATION PASSED" & jobs+=($!)
run together run_playthrough "PLAYTHROUGH PASSED" & jobs+=($!)
run computer run_playthrough "PLAYTHROUGH PASSED" --computer & jobs+=($!)
status=0
for i in "${!jobs[@]}"; do
	wait "${jobs[$i]}" || { status=1; echo "FOUT: ${names[$i]}" >&2; }
	cat "$logs/${names[$i]}"
done
exit "$status"
