#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
prefix="${1:-$HOME/.local}"
"$root/scripts/build.sh"
cmake --install "$root/build" --prefix "$prefix"
rm -f -- "$prefix/bin/sung" "$prefix/share/applications/sung.desktop" "$prefix/share/icons/hicolor/scalable/apps/sung.svg" "$prefix/share/icons/hicolor/512x512/apps/sung.png"
if command -v gtk-update-icon-cache >/dev/null; then gtk-update-icon-cache -f -t "$prefix/share/icons/hicolor"; fi
python3 -m venv "$prefix/lib/resona/runtime"
"$prefix/lib/resona/runtime/bin/python" -m pip install --disable-pip-version-check -r "$prefix/lib/resona/requirements.txt"
if command -v update-desktop-database >/dev/null; then update-desktop-database "$prefix/share/applications"; fi
printf 'Installed Resona to %s/bin/resona\n' "$prefix"
