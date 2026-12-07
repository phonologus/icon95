#!/bin/sh
# Runs tests/graphics.icn (graphics on a hidden canvas, so no display is
# needed) and compares its output with tests/graphics.std. Needs icon95
# ($ICON95, or built from $ICON95SRC, default this checkout) and a display
# server: $ICON95GRAPHICS, by default the one build.sh installed
# (../libexec/icon95-graphics); without one it says so and checks nothing.
# The X11 server's fonts are X's, so its output is tests/graphics-x11.std,
# the headless server's misc-fixed, tests/graphics-headless.std, and
# fontconfig's (DejaVu Sans for sans: Debian's fonts-dejavu-core) for the
# SDL server off macOS and the Wayland server, tests/graphics-fontconfig.std;
# GRAPHICSSTD names other expected output. Then tests/leak.icn: closed
# windows, clones and all, freed in icon95-vm and the server.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
vm=${VM:-$here/bin/icon95-vm}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -z "${ICON95:-}" ]; then
	src=$(cd "${ICON95SRC:-$here/..}" && pwd)
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c"
	ICON95=$tmp/icon95
fi
# the default server, or (as icon95-vm falls back) the headless one where
# that is the X11 server and there is no X display
if [ -z "${ICON95GRAPHICS:-}" ]; then
	ICON95GRAPHICS=$here/../libexec/icon95-graphics
	case $("$ICON95GRAPHICS" -version 2>/dev/null) in
	*X11*) [ -n "${DISPLAY:-}" ] || ICON95GRAPHICS=$here/../libexec/icon95-graphics-headless ;;
	esac
fi
export ICON95GRAPHICS
unset ICON95ANTIALIAS # the default (on), whatever the user's
if [ ! -x "$ICON95GRAPHICS" ]; then
	echo "graphics: no display server ($ICON95GRAPHICS): not checked"
	exit 0
fi
# the X11 server's fonts are X's
case $("$ICON95GRAPHICS" -version 2>/dev/null) in
*X11*) GRAPHICSSTD=${GRAPHICSSTD:-$here/tests/graphics-x11.std} ;;
*headless*) GRAPHICSSTD=${GRAPHICSSTD:-$here/tests/graphics-headless.std} ;;
*SDL*) [ "$(uname)" = Darwin ] || GRAPHICSSTD=${GRAPHICSSTD:-$here/tests/graphics-fontconfig.std} ;;
*Wayland*) GRAPHICSSTD=${GRAPHICSSTD:-$here/tests/graphics-fontconfig.std} ;;
esac
cp "$here/tests/graphics.icn" "$tmp"
(cd "$tmp" && "$ICON95" build -o graphics graphics.icn)
(cd "$tmp" && "$vm" ./graphics >out 2>&1) || true
# leak.icn: windows closed while clones hold them, freed (2026-12-07)
cp "$here/tests/leak.icn" "$tmp"
(cd "$tmp" && "$ICON95" build -o leak leak.icn)
(cd "$tmp" && "$vm" ./leak >leak.out 2>&1) || true
fail=0
if [ "$(cat "$tmp/leak.out")" != "leak: done" ]; then
	echo "graphics: leak: FAIL"
	cat "$tmp/leak.out"
	fail=1
fi
if diff "${GRAPHICSSTD:-$here/tests/graphics.std}" "$tmp/out"; then
	[ $fail = 0 ] && echo "graphics: pass"
else
	echo "graphics: FAIL"
	exit 1
fi
exit $fail
