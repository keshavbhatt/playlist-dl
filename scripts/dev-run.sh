#!/usr/bin/env bash
# Runs the dev build against the kf6-core24 runtime content snap, the very
# libraries the shipped playlist-dl snap uses. Host fonts, display and D-Bus work
# directly; Chromium's sandbox stays ON.
#
#   scripts/dev-run.sh                 # launch the app
#   scripts/dev-run.sh --ctest [args]  # run the test suite (env baked in by CMake)
#   scripts/dev-run.sh -- --some-flag  # pass arguments to playlist-dl
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="${PLDL_BUILD_DIR:-$DIR/build}"

# shellcheck source=snap-runtime-env.sh
source "$DIR/scripts/snap-runtime-env.sh"

[ -d "$PLDL_RT/usr/lib/x86_64-linux-gnu" ] || {
    echo "kf6-core24 runtime snap missing: sudo snap install kf6-core24" >&2; exit 1; }

if [ "${1:-}" = "--ctest" ]; then
    # ctest from the cmake snap (libc only), the cmake that configured the
    # build. The tests get the runtime env through their CTest ENVIRONMENT
    # property (tests/CMakeLists.txt, from PLDL_SNAP_RUNTIME*).
    cd "$BUILD"
    exec /snap/cmake/current/bin/ctest --output-on-failure "${@:2}"
fi

pldl_prepare_runtime_farm "$BUILD"

# The app starts host programs (downloads, conversion, the preview player, the
# engine's JavaScript runtime and python). They would inherit the
# runtime snap's libraries and Qt plugins set below and fail, so they run
# through small wrappers, first on PATH, that drop the runtime environment.
# env (libc only) clears LD_LIBRARY_PATH before the shell starts: the host
# /bin/sh itself breaks on the core24 libraries. The shipped snap and Flatpak
# bring their own programs.
shims="$BUILD/dev-run-bin"
mkdir -p "$shims"
rm -f "$shims"/*
for tool in aria2c ffmpeg ffprobe deno qjs node mpv python3; do
    host="$(command -v "$tool" || true)"
    [ -n "$host" ] || continue
    {
        echo '#!/usr/bin/env -S -u LD_LIBRARY_PATH /bin/sh'
        echo 'unset QT_PLUGIN_PATH QTWEBENGINEPROCESS_PATH QTWEBENGINE_RESOURCES_PATH'
        echo 'unset LIBGL_DRIVERS_PATH GBM_BACKENDS_PATH LIBVA_DRIVERS_PATH DRIRC_CONFIGDIR'
        echo 'unset __EGL_VENDOR_LIBRARY_DIRS SPA_PLUGIN_DIR PIPEWIRE_MODULE_DIR'
        echo 'unset QT_FORCE_STDERR_LOGGING QT_QPA_PLATFORMTHEME QT_LOGGING_RULES'
        echo "exec '$host' \"\$@\""
    } > "$shims/$tool"
    chmod +x "$shims/$tool"
done
export PATH="$shims:$PATH"

pldl_export_runtime_env "$BUILD"
# Route file dialogs and file opening through xdg-desktop-portal so they use
# the system dialogs (the KDE platform-theme plugin is not in the runtime snap;
# a host QT_QPA_PLATFORMTHEME like qt5ct would otherwise force Qt's own dialog).
# The shipped snap/flatpak get the native theme from their runtime instead.
export QT_QPA_PLATFORMTHEME="${QT_QPA_PLATFORMTHEME_OVERRIDE:-xdgdesktopportal}"
# Everything of the app at debug, minus the page's own console (pldl.web.js), which
# is chatty; add "pldl.web.js.debug=true" to QT_LOGGING_RULES when you need it.
export QT_LOGGING_RULES="${QT_LOGGING_RULES:-pldl.*.debug=true;pldl.web.js.debug=false}"

[ "${1:-}" = "--" ] && shift
cd "$DIR"
exec "$BUILD/src/playlist-dl" "$@"
