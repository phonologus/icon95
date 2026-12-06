#!/bin/sh
# Builds the IPL's C functions (ipl/cfuncs, from $ICONSRC, by default
# ../icon beside this repository) against include/icall.h, as their
# Makefile does, into a library and cfunc.icn, then runs tests/cfuncs.icn
# on icon95-vm and compares its output with tests/cfuncs.std (with
# tests/argext.c, our own, which uses ArgExternal). With iconx
# ($ICONBIN, else icon95's tools/iconx/build.sh) it also runs the same
# program on iconx with the same library, and shows any difference.
#
# Needs a C compiler, icon95 ($ICON95, or built from $ICON95SRC, default this
# checkout) and the Icon sources.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
vm=${VM:-$here/bin/icon95-vm}
icon=$(cd "${ICONSRC:-$here/../../icon}" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -z "${ICON95:-}" ]; then
	src=$(cd "${ICON95SRC:-$here/..}" && pwd)
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c"
	ICON95=$tmp/icon95
	export ICON95ROOT="$src" # for the IPL (link io)
fi
CC=${CC:-cc}
funcs="argext bitcount external files fpoll internal lgconv osf pack ppm process tconnect"
cp "$icon"/ipl/cfuncs/*.c "$icon"/ipl/cfuncs/mkfunc.sh "$here/include/icall.h" "$here/tests/argext.c" \
	"$here/tests/cfuncs.icn" "$tmp"
cd "$tmp"
for f in $funcs; do
	$CC -O2 -fPIC -w -c $f.c
done
case "$(uname -s)" in
Darwin*) $CC -bundle -undefined dynamic_lookup -o libcfunc.so *.o ;;
*) $CC -shared -fPIC -o libcfunc.so *.o ;;
esac
sh mkfunc.sh libcfunc.so $(for f in $funcs; do printf '%s.o ' $f; done) >cfunc.icn
IPATH=$tmp "$ICON95" build -o cfuncs cfuncs.icn
FPATH=$tmp "$vm" cfuncs >got.out 2>/dev/null
if diff "$here/tests/cfuncs.std" got.out; then
	echo "cfuncs: pass"
else
	echo "cfuncs: FAIL"
	exit 1
fi
ICONBIN=${ICONBIN:-$(sh "${ICON95SRC:-$here/..}/tools/iconx/build.sh" 2>/dev/null || true)}
if [ -x "${ICONBIN:-}/iconx" ]; then
	# io and the IPL files it links, in turn (random, strings, ...)
	todo=io done=
	while [ -n "$todo" ]; do
		set -- $todo
		f=$1
		shift
		todo="$*"
		case " $done " in *" $f "*) continue ;; esac
		done="$done $f"
		cp "$icon/ipl/procs/$f.icn" .
		todo="$todo $(sed -n 's/^ *link  *//p' $f.icn | tr ',' ' ')"
	done
	for f in $done; do
		"$ICONBIN/icont" -s -c $f.icn
	done
	"$ICONBIN/icont" -s -c cfunc.icn
	"$ICONBIN/icont" -s -o cfuncs-x cfuncs.icn
	FPATH=$tmp "$ICONBIN/iconx" ./cfuncs-x >iconx.out 2>/dev/null || true
	# Expected: iconx's default image of an external without data is
	# garbled (Gcon's design/design.md, "loadfunc").
	if diff iconx.out got.out >diff.out; then
		echo "cfuncs: identical to iconx"
	else
		echo "cfuncs: differences from iconx:"
		cat diff.out
	fi
fi
