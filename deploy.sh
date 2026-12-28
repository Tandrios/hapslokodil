#!/usr/bin/env bash
# Installs build/latest.apk on a phone through wireless debugging.
#   ./deploy.sh pair IP:PORT CODE   once, to pair with the phone
#   ./deploy.sh                     find the paired phone on the network and install
#   ./deploy.sh IP:PORT             same, when the phone is not found automatically
set -euo pipefail
cd "$(dirname "$0")"
ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"

if [[ "${1:-}" == "pair" ]]; then
	exec "$ADB" pair "${2:?IP:PORT ontbreekt}" "${3:?koppelcode ontbreekt}"
fi
[[ -f build/latest.apk ]] || { echo "FOUT: draai eerst ./build.sh" >&2; exit 1; }

target="${1:-}"
if [[ -n "$target" ]]; then
	"$ADB" connect "$target"
else
	# adb connects to paired phones by itself, but needs a few seconds after starting.
	"$ADB" start-server
	for _ in {1..10}; do
		mapfile -t found < <("$ADB" devices | awk '$1 ~ /_adb-tls-connect/ && $2 == "device" {print $1}')
		(( ${#found[@]} == 0 )) || break
		sleep 1
	done
	if (( ${#found[@]} != 1 )); then
		echo "FOUT: ${#found[@]} telefoons gevonden. Staat draadloze foutopsporing aan? Probeer anders ./deploy.sh IP:POORT" >&2
		exit 1
	fi
	target="${found[0]}"
fi
"$ADB" -s "$target" install -r "$(readlink -f build/latest.apk)"
