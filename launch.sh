#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
out="$HOME/nova-build"
if [[ ! -x "$out/nova" ]] || [[ -n "$(find . -maxdepth 1 -type f \( -name '*.qml' -o -name '*.js' -o -name '*.wav' -o -name '*.cpp' -o -name '*.hpp' -o -name CMakeLists.txt \) -newer "$out/nova" -print -quit)" ]]; then
    cmake -S . -B "$out"
    cmake --build "$out" -j2
fi
if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
    export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-xcb}"
    export QT_QUICK_BACKEND="${QT_QUICK_BACKEND:-software}"
fi
exec "$out/nova" "$@"
