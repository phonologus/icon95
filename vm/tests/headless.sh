#!/bin/sh
# The headless display server's tests: graphics.sh and ref.sh, run with
# icon95-graphics-headless (../graphics/headless; built here unless
# $ICON95GRAPHICS names one), which needs no display (it has no windows,
# so window.sh does not apply). It draws with icon95's own rasterizer and
# X's misc-fixed fonts: ref.sh allows a few pixels at arc edges and any
# text (tests/ref/tolerance-headless), and graphics.sh's output is
# tests/graphics-headless.std (the X11 server's but for the fonts). And the
# fallback: icon95-vm runs it where the default server has no display, or
# there is none.
#
#   tests/headless.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
src=$(cd "$here/.." && pwd)
if [ -z "${ICON95GRAPHICS:-}" ]; then
	sh "$src/graphics/headless/build.sh" >/dev/null || exit 2
	ICON95GRAPHICS=$src/graphics/bin/icon95-graphics-headless
fi
export ICON95GRAPHICS
fail=0
sh "$here/tests/graphics.sh" || fail=1
sh "$here/tests/ref.sh" || fail=1

# The fallback: icon95-vm with no default server beside it, or one with no
# display (the X11 or Wayland server without DISPLAY or WAYLAND_DISPLAY,
# if built: the Wayland one then tries the X11 one), runs the
# headless server: hidden canvases work, and a window cannot be opened.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/root"
cp "${VM:-$here/bin/icon95-vm}" "$tmp/root/icon95-vm"
cp "$ICON95GRAPHICS" "$tmp/root/icon95-graphics-headless"
cat >"$tmp/fb.icn" <<'ICN'
procedure main()
   p := open("p", "g", "canvas=hidden", "size=20,10", "bg=white") | stop("no hidden canvas")
   Fg(p, "red"); FillRectangle(p, 0, 0, 10, 10)
   write("hidden canvas: ", Pixel(p, 5, 5, 1, 1), " ", Pixel(p, 15, 5, 1, 1))
   write("WriteImage: ", (WriteImage(p, "fb.png") & "written") | "failed")
   write("window: ", image(open("w", "g")) | "open fails")
end
ICN
printf 'hidden canvas: 65535,0,0 65535,65535,65535\nWriteImage: written\nwindow: open fails\n' >"$tmp/want"
ICON95=${ICON95:-}
if [ -z "$ICON95" ]; then
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c"
	ICON95=$tmp/icon95
fi
(cd "$tmp" && ICON95ROOT=$src "$ICON95" build -o fb fb.icn)
fallback() { # NAME: run fb with icon95-vm in the scratch root, no display
	(cd "$tmp" && env -u DISPLAY -u WAYLAND_DISPLAY -u ICON95GRAPHICS ICON95VM="$tmp/root/icon95-vm" ./fb >got 2>&1) || true
	cmp -s "$tmp/want" "$tmp/got" && echo "fallback ($1): pass" ||
		{ echo "FAIL fallback ($1): $(cat "$tmp/got")"; fail=1; }
}
fallback "no default server"
if [ -x "$src/graphics/bin/icon95-graphics-x11" ]; then
	cp "$src/graphics/bin/icon95-graphics-x11" "$tmp/root/icon95-graphics"
	fallback "the X11 server, no DISPLAY"
	cp "$src/graphics/bin/icon95-graphics-x11" "$tmp/root/icon95-graphics-x11"
fi
if [ -x "$src/graphics/bin/icon95-graphics-wayland" ]; then
	cp "$src/graphics/bin/icon95-graphics-wayland" "$tmp/root/icon95-graphics"
	fallback "the Wayland server (and X11's, if built), no display"
fi
[ $fail = 0 ] && echo "headless: pass" || echo "headless: FAIL"
exit $fail
