#!/usr/bin/env bash
# Installs build/latest.apk on a phone through wireless debugging.
#   ./deploy.sh pair IP:PORT CODE   once, to pair with the phone
#   ./deploy.sh IP:PORT             connect and install
#   ./deploy.sh                     install on the phone that is already connected
set -euo pipefail
cd "$(dirname "$0")"
ADB="${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb"

if [[ "${1:-}" == "pair" ]]; then
	exec "$ADB" pair "${2:?IP:PORT ontbreekt}" "${3:?koppelcode ontbreekt}"
fi
[[ -f build/latest.apk ]] || { echo "FOUT: draai eerst ./build.sh" >&2; exit 1; }
target=()
if [[ -n "${1:-}" ]]; then
	"$ADB" connect "$1"
	target=(-s "$1")
fi
"$ADB" "${target[@]}" install -r "$(readlink -f build/latest.apk)"
