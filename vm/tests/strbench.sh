#!/bin/sh
# String benchmarks: Icon 9.5's string and cset operations on a subject
# of 1,000 bytes, built once by icon95 and timed on icon95-vm, and built by
# icont and timed on iconx; ns per iteration (wall clock, the best of
# three), and icon95-vm's time as a fraction of iconx's: the bar the byte
# paths are measured against (Gcon's design/design.md, "Implementation: the byte
# path is iconx's"). As tests/bench.sh, which times single operations.
#
#   tests/strbench.sh [iterations]    # default 100000
#
# Needs icon95 ($ICON95, or built from $ICON95SRC, default this checkout), and
# iconx: $ICONBIN, or built by icon95's tools/iconx/build.sh; without it
# the iconx column is left out.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
vm=${VM:-$here/bin/icon95-vm}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -z "${ICON95:-}" ]; then
	src=$(cd "${ICON95SRC:-$here/..}" && pwd) || exit 2
	${CC:-cc} -std=c11 -O2 -DICON95_VERSION='"test"' -I"$src/vm/src" -o "$tmp/icon95" "$src"/src/*.c "$src/vm/src/gen_tables.c" || exit 2
	ICON95=$tmp/icon95
fi
ICONBIN=${ICONBIN:-$(sh "${ICON95SRC:-$here/..}/tools/iconx/build.sh" 2>/dev/null)}
[ -x "$ICONBIN/iconx" ] || ICONBIN=
N=${1:-100000}
${CC:-cc} -std=c11 -O1 -o "$tmp/besttime" "$here/tests/besttime.c" || exit 2
best() { "$tmp/besttime" "$@" || exit 2; }
printf '%-12s %9s %9s %8s\n' benchmark "iconx ns" "c ns" "c/iconx"
while IFS='|' read -r name body; do
	cat >"$tmp/b.icn" <<EOF
procedure main()
   local x, S, s, c, W
   S := repl("the quick brown fox jumps; ", 40)
   W := "the quick\tbrown\tfox"
   c := &letters
   every 1 to $N do $body
end
EOF
	(cd "$tmp" && "$ICON95" build -o b b.icn) || exit 2
	c=$(best "$vm" "$tmp/b")
	i=0
	if [ "$ICONBIN" ]; then
		(cd "$tmp" && "$ICONBIN/icont" -s -o bi b.icn) || exit 2
		i=$(best "$ICONBIN/iconx" "$tmp/bi")
	fi
	awk -v n="$name" -v i="$i" -v c="$c" -v N="$N" 'BEGIN {
		printf "%-12s %9s %9.1f %8s\n", n, i ? sprintf("%.1f", i/N) : "-",
			c/N, i ? sprintf("%.2f", c/i) : "-" }'
done <<'EOF'
concat|x := S || "abc"
section|x := S[100:600]
streq|S == S[1:0]
bang|every !S
many|S ? while tab(upto(c)) do tab(many(c))
moveall|S ? while move(1)
reverse|x := reverse(S)
trim|x := trim(S || "      ")
repl|x := repl("ab", 500)
center|x := center("abc", 1000, "-")
map|x := map(S, &lcase, &ucase)
csetof|x := cset(S)
csetstr|x := string(&letters)
image|x := image(S)
detab|x := detab(W)
ordchar|x := char(ord("a"))
find|every find("fox", S)
size|x := *S
EOF
