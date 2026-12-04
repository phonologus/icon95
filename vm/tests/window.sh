#!/bin/sh
# Window tests: these open real windows (briefly), so they need a
# display, and a display server ($ICON95GRAPHICS, by default the one
# build.sh installed, ../libexec/icon95-graphics; without one it says so
# and checks nothing). Each window/NAME.icn runs with ICONSDL_TEST_EVENTS
# set from NAME.script (the server pushes those keystrokes and clicks
# into the window as it opens); its standard output and error must
# match NAME.std. NAME.env, if present, holds VAR=value lines added to
# its environment. Most come from icon-sdl's sdl/tests/win, whose
# expected output is iconx's.
#
#   tests/window.sh [name ...]
#
# Needs icon95 ($ICON95, or built from $ICON95SRC, default this checkout).
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
${CC:-cc} -std=c11 -O1 -o "$tmp/timeout" "$here/tests/timeout.c" || exit 2
src=$(cd "${ICON95SRC:-$here/..}" && pwd) || exit 2
if [ -z "${ICON95:-}" ]; then
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c" || exit 2
	ICON95=$tmp/icon95
fi
ICON95ROOT=${ICON95ROOT:-$src}
export ICON95ROOT
export ICON95GRAPHICS=${ICON95GRAPHICS:-$src/libexec/icon95-graphics}
if [ ! -x "$ICON95GRAPHICS" ]; then
	echo "window: no display server ($ICON95GRAPHICS): not checked"
	exit 0
fi
case $("$ICON95GRAPHICS" -version 2>/dev/null) in
*X11*) [ -n "${DISPLAY:-}" ] || { echo "window: no X display (DISPLAY): not checked"; exit 0; } ;;
*Wayland*) [ -n "${WAYLAND_DISPLAY:-}" ] || { echo "window: no Wayland compositor (WAYLAND_DISPLAY): not checked"; exit 0; } ;;
*headless*) echo "window: the headless server has no windows: not checked"; exit 0 ;;
esac
export ICON95VM=${ICON95VM:-$here/bin/icon95-vm}
if [ $# -eq 0 ]; then
	set -- $(cd "$here/tests/window" && ls *.icn | sed 's/\.icn$//')
fi
pass=0 fail=0
cd "$tmp" || exit 2
for n; do
	d=$here/tests/window
	cp "$d/$n.icn" .
	script=""
	[ -f "$d/$n.script" ] && script=$(cat "$d/$n.script")
	envs=""
	[ -f "$d/$n.env" ] && envs=$(cat "$d/$n.env")
	env $envs ICONSDL_TEST_EVENTS="$script" "$tmp/timeout" 30 "$ICON95" run "$n.icn" >"$n.out" 2>&1 ||
		echo "exit status $?" >>"$n.out"
	if cmp -s "$d/$n.std" "$n.out"; then
		pass=$((pass + 1))
	else
		fail=$((fail + 1))
		echo "FAIL $n"
		diff "$d/$n.std" "$n.out" | head -10
	fi
done
echo "window: $pass pass, $fail fail"
[ $fail -eq 0 ]
