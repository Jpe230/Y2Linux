#!/bin/sh
# Offline candidate builder. Never publishes, signs or flashes a device.
set -eu
cd "$(dirname "$0")/../.."
[ "$(uname -sm)" = "Linux x86_64" ] || { echo 'Requires a Linux x86_64 build host' >&2; exit 1; }
[ "$#" -eq 1 ] || { echo 'Provide the unpacked stock Y2 FM firmware directory' >&2; exit 1; }
stock=$(realpath "$1")
python3 - "$stock" <<'PY'
from pathlib import Path
import sys
from tools.production.package import RESTORE
from tools.production.layout import digest, STOCK_SCATTER_SHA256
for name, expected in {**RESTORE, 'MT6582_Android_scatter.txt': STOCK_SCATTER_SHA256}.items():
    file = Path(sys.argv[1]) / name
    if not file.is_file() or digest(file) != expected:
        raise SystemExit('Missing or incompatible stock input ' + name)
PY
build=out/spotify-build
name=Y2Reborn-Spotify-322-first-install
first=out/$name
[ ! -e "$first" ] && [ ! -e "$first.zip" ] || { echo 'Move the previous candidate first' >&2; exit 1; }
python3 tools/production/build.py --public --output "$build"
# Stock BusyBox lacks tar -z. Confirm that the final config applied the overlay.
set -- "$build"/buildroot/build/busybox-[0-9]*/.config
[ "$#" -eq 1 ] && [ -f "$1" ] || { echo 'Expected one BusyBox configuration' >&2; exit 1; }
for option in TAR SHA256SUM FEATURE_SEAMLESS_GZ; do
    grep -qx "CONFIG_$option=y" "$1" || { echo "Missing BusyBox $option" >&2; exit 1; }
done
python3 tools/production/check_elf.py "$build/buildroot/target"
python3 tools/production/check_installed_arm.py --build "$build"
python3 tools/production/release_inventory.py --build "$build" --output "$build/release-inventory.json"
python3 tools/production/package.py --public --build "$build" --stock "$stock" --output "$first"
python3 tools/production/validate.py "$first" --build "$build"
# The general OTA scanner rejects any Y2DATA.img. The first-install package
# separately validates its freshly built, empty seed before we scan metadata.
python3 tools/production/privacy.py --tree "$first/metadata"
python3 tools/production/privacy.py --root-image "$first/Y2ROOT.img"
(cd out && zip -qr -6 "$name.zip" "$name" && unzip -tq "$name.zip" && sha256sum "$name.zip" > "$name.zip.sha256")
