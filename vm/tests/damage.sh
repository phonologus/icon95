#!/bin/sh
# The damage test: from each program given, icon95 builds a file, and
# every variant of it below must give the same output, messages and exit
# status from icon95-vm -dis built here with the address and undefined
# behaviour sanitizers as from icon95 dis (the root's icon95-vm, built
# without them):
#
#   - the encoded program truncated at each length;
#   - each byte of it changed (two ways), and the checksum then made
#     right again, so that the change reaches the decoder's other checks
#     and the validator rather than stopping at the checksum (and some
#     variants are valid programs, whose listings are compared).
#
# Needs icon95 ($ICON95, or built from $ICON95SRC, default this checkout).
set -u
# icon95 exits without freeing what it built, as icont does: no leak checks
# (ASan makes them on Linux, by default)
export ASAN_OPTIONS=detect_leaks=0${ASAN_OPTIONS:+:$ASAN_OPTIONS}
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -z "${ICON95:-}" ]; then
	src=$(cd "${ICON95SRC:-$here/..}" && pwd) || exit 2
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c" || exit 2
	ICON95=$tmp/icon95
	export ICON95ROOT="${ICON95ROOT:-$src}"
fi
${CC:-cc} -std=gnu11 -ffp-contract=off -g -O1 -fsanitize=address,undefined -fno-sanitize-recover=all \
	-I"$here/../deps/stb" -o "$tmp/icon95-vm" "$here"/src/*.c -lm || exit 2
${CC:-cc} -std=c11 -O1 -o "$tmp/damage" "$here/tests/damage.c" || exit 2
pass=0 fail=0
for f in "$@"; do
	(cd "$(dirname "$f")" && "$ICON95" build -o "$tmp/prog" "$(basename "$f")") || exit 2
	rm -rf "$tmp/v" && mkdir "$tmp/v"
	"$tmp/damage" "$tmp/prog" "$tmp/v" || exit 2
	for v in "$tmp"/v/*; do
		"$ICON95" dis "$v" >"$tmp/want" 2>&1
		echo "status $?" >>"$tmp/want"
		"$tmp/icon95-vm" -dis "$v" >"$tmp/got" 2>&1
		echo "status $?" >>"$tmp/got"
		if cmp -s "$tmp/want" "$tmp/got"; then
			pass=$((pass + 1))
		else
			fail=$((fail + 1))
			if [ "$fail" -le 10 ]; then
				echo "FAIL $f variant $(basename "$v")"
				diff -a "$tmp/want" "$tmp/got" | head -6
			fi
		fi
	done
done
echo "damage: $pass identical, $fail differ"
[ "$fail" -eq 0 ]
