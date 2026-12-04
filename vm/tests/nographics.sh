#!/bin/sh
# icon95 -nographics: tests/nographics.icn, built with icon95 build
# -nographics and run, and translated and run by icon95 run -nographics,
# must give tests/nographics.std, with no display server ($ICON95GRAPHICS
# names none: a program that started one would say so); and linking the
# graphics library must be refused when the program is translated.
# Needs icon95 ($ICON95, or built from $ICON95SRC, default this checkout).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
src=$(cd "${ICON95SRC:-$here/..}" && pwd)
vm=${VM:-$here/bin/icon95-vm}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -z "${ICON95:-}" ]; then
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c"
	ICON95=$tmp/icon95
fi
export ICON95ROOT=$src ICON95VM=$vm ICON95GRAPHICS=$tmp/no-display-server
fail=0
problem() { echo "FAIL $*"; fail=1; }
cp "$here/tests/nographics.icn" "$tmp"
(cd "$tmp" && "$ICON95" build -nographics -o nographics nographics.icn)
(cd "$tmp" && ./nographics >out 2>&1) || true
diff "$here/tests/nographics.std" "$tmp/out" || problem "icon95 build -nographics: not tests/nographics.std"
(cd "$tmp" && "$ICON95" run -nographics nographics.icn >run.out 2>&1) || true
diff "$here/tests/nographics.std" "$tmp/run.out" || problem "icon95 run -nographics: not tests/nographics.std"
printf 'link graphics\nprocedure main()\nend\n' >"$tmp/lk.icn"
if (cd "$tmp" && "$ICON95" build -nographics -o lk lk.icn) >"$tmp/lk.out" 2>&1; then
	problem "icon95 build -nographics: linked the graphics library"
fi
grep -q "graphics.icn" "$tmp/lk.out" || problem "link graphics: $(cat "$tmp/lk.out")"
(cd "$tmp" && "$ICON95" build -o lk lk.icn) >"$tmp/lk.out" 2>&1 || problem "link graphics (with graphics): $(cat "$tmp/lk.out")"
[ $fail = 0 ] && echo "nographics: pass" || echo "nographics: FAIL"
exit $fail
