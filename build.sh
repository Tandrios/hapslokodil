#!/usr/bin/env bash
# Builds a signed release APK from the current working tree into build/.
set -euo pipefail
cd "$(dirname "$0")"

GODOT="${GODOT:-$HOME/.local/bin/godot}"
SDK="${ANDROID_HOME:-$HOME/Android/Sdk}"
JAVA="${JAVA_HOME:-/usr/lib/jvm/java-21-openjdk-amd64}"
BUILD_TOOLS="$SDK/build-tools/36.1.0"
SIGNING_DIR="$HOME/.config/hapslokodil"
APP_ID="nl.tandriessen.hapslokodil"
GODOT_VERSION="4.8.stable"

fail() { echo "FOUT: $*" >&2; exit 1; }

actual="$("$GODOT" --headless --version 2>/dev/null | tail -1)"
[[ "$actual" == "$GODOT_VERSION".* ]] || fail "Godot $GODOT_VERSION nodig, gevonden: $actual"
[[ -x "$BUILD_TOOLS/apksigner" ]] || fail "Android build-tools ontbreken in $BUILD_TOOLS"
[[ -f "$SIGNING_DIR/signing.env" ]] || fail "$SIGNING_DIR/signing.env ontbreekt"

# The version follows Git: tag for the name, number of commits for the code.
name="$(git describe --tags --always)"
[[ -z "$(git status --porcelain)" ]] || name="$name-dirty"
code="$(git rev-list --count HEAD)"
out="$PWD/build/hapslokodil-$name.apk"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/project" "$work/config/godot" build
git ls-files -co --exclude-standard -z | while IFS= read -r -d '' f; do
	[[ ! -e "$f" ]] || cp --parents "$f" "$work/project/"
done
sed -i -e "s|^version/code=.*|version/code=$code|" \
	-e "s|^version/name=.*|version/name=\"$name\"|" "$work/project/export_presets.cfg"

# Separate editor settings, so the build does not depend on a personal Godot setup.
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CONFIG_HOME="$work/config"
cat > "$work/config/godot/editor_settings-4.8.tres" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$SDK"
export/android/java_sdk_path = "$JAVA"
EOF

echo "== Importeren"
"$GODOT" --headless --path "$work/project" --import

echo "== Tests"
if [[ -f tests/run_tests.gd ]]; then
	"$GODOT" --headless --path "$work/project" --script res://tests/run_tests.gd
else
	echo "Nog geen tests aanwezig (komen bij mijlpaal 1)."
fi

echo "== Exporteren: $name (code $code)"
set -a
# shellcheck disable=SC1091
source "$SIGNING_DIR/signing.env"
set +a
"$GODOT" --headless --path "$work/project" --export-release Android "$work/app.apk"
[[ -s "$work/app.apk" ]] || fail "Godot heeft geen APK gemaakt"

echo "== Controleren"
certs="$("$BUILD_TOOLS/apksigner" verify --print-certs "$work/app.apk")" || fail "handtekening ongeldig"
expected="$(cat signing-certificate.sha256)"
grep -qi "SHA-256 digest: $expected" <<<"$certs" || fail "APK is met een andere sleutel ondertekend"
badging="$("$BUILD_TOOLS/aapt2" dump badging "$work/app.apk")"
grep -q "^package: name='$APP_ID' versionCode='$code' versionName='$name'" <<<"$badging" || fail "app-ID of versie klopt niet"
! grep -q "^application-debuggable" <<<"$badging" || fail "APK is een debugversie"
permissions="$("$BUILD_TOOLS/aapt2" dump permissions "$work/app.apk")"
! grep -q "android.permission.INTERNET" <<<"$permissions" || fail "APK vraagt internetrecht"

mv "$work/app.apk" "$out"
ln -sfn "$(basename "$out")" build/latest.apk
echo "Klaar: $out"
