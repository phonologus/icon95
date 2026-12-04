#!/bin/sh
# A built program's header (src/driver.c, header; doc/internals/
# program.md): which runtime it runs on. With stand-ins for each that
# say which ran and with what: $ICON95VM; $ICON95; the icon95-vm it was built
# with (GCVM); a icon95 beside it, only where that is gone (a program
# copied with its icon95); the icon95 that built it (GCBIN); icon95 on PATH.
# A stale icon95 beside the program must not take the place of the
# runtime it was built with.
#
#   src/tests/header.sh
#
# Needs icon95 ($ICON95, or built from $ICON95SRC, default this checkout).
set -u
here=$(cd "$(dirname "$0")/../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/icon95bin"
if [ -z "${ICON95:-}" ]; then
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$here/vm/src" -o "$tmp/icon95bin/icon95" "$here"/src/*.c "$here/vm/src/gen_tables.c" || exit 2
	ICON95=$tmp/icon95bin/icon95
fi
G=$ICON95
unset ICON95 ICON95VM
fail=0

# stand NAME ROLE: a stand-in that prints its role and its arguments
stand() {
	printf '#!/bin/sh\necho "%s $*"\n' "$2" >"$1"
	chmod +x "$1"
}
mkdir -p "$tmp/rec" "$tmp/p" "$tmp/path" "$tmp/env"
stand "$tmp/rec/icon95-vm" "recorded icon95-vm"
stand "$tmp/rec/icon95" "recorded icon95"
stand "$tmp/p/icon95" "icon95 beside"
stand "$tmp/path/icon95" "icon95 on PATH"
stand "$tmp/env/vm" ICON95VM
stand "$tmp/env/icon95" ICON95

# the program, its header's recorded paths the stand-ins
printf 'procedure main()\nend\n' >"$tmp/p.icn"
(cd "$tmp" && "$G" build -o built p.icn) || exit 2
head -1 "$tmp/built" | grep -q '^#!/bin/sh$' || { echo "header: not a shell header" >&2; exit 1; }
sed -n 2p "$tmp/built" | grep -q '^GCBIN=' && sed -n 3p "$tmp/built" | grep -q '^GCVM=' ||
	{ echo "header: GCBIN and GCVM are not lines 2 and 3" >&2; exit 1; }
{
	echo '#!/bin/sh'
	echo "GCBIN='$tmp/rec/icon95'"
	echo "GCVM='$tmp/rec/icon95-vm'"
	tail -n +4 "$tmp/built"
} >"$tmp/p/prog"
chmod +x "$tmp/p/prog"

# want WHAT ENV...: running ./prog a b, with ENV, runs WHAT
want() {
	what=$1
	shift
	got=$(cd "$tmp/p" && env -i PATH="$tmp/path:/usr/bin:/bin" "$@" ./prog a b 2>&1)
	if [ "$got" != "$what" ]; then
		echo "header: with ${*:-nothing set}: want \"$what\", got \"$got\"" >&2
		fail=1
	fi
}

want "ICON95VM ./prog a b" ICON95VM="$tmp/env/vm"
want "ICON95 run ./prog a b" ICON95="$tmp/env/icon95"
want "recorded icon95-vm ./prog a b"	# not the icon95 beside it
rm "$tmp/rec/icon95-vm"
want "icon95 beside run ./prog a b"	# copied, with its icon95
rm "$tmp/p/icon95"
want "recorded icon95 run ./prog a b"
rm "$tmp/rec/icon95"
want "icon95 on PATH run ./prog a b"
[ $fail = 0 ] && echo "header: 6 cases, 0 problems"
exit $fail
