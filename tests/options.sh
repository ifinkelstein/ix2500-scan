#!/bin/bash
# Test option handling with a fake scanner. Usage: tests/options.sh
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/bin" "$t/out"
cat >"$t/bin/scanimage" <<'EOF'
#!/bin/bash
case "$*" in
  *%d%n*) echo "fake:iX2500" ;;
  *-A*) printf '    --page-loaded[=(yes|no)] [yes] [hardware]\n    --cover-open[=(yes|no)] [no] [hardware]\n' ;;
  *)
    printf '%s\n' "$*" >"$FAKE_LOG"
    for a in "$@"; do case $a in --batch=*) f=${a#--batch=} ;; esac; done
    magick -size 200x260 xc:white -fill black -draw "rectangle 50,50 150,150" "$(printf "$f" 1)"
    exit 7 ;;
esac
EOF
chmod +x "$t/bin/scanimage"
export IX2500_PREFIX=$t FAKE_LOG=$t/args SCAN_DIR=$t/out

fails=0
# check STATUS PATTERN ARGS...: exit status and combined output must match
check() {
  local want=$1 pat=$2 got text; shift 2
  text=$(/bin/bash "$here/bin/scan" "$@" 2>&1); got=$?
  if [ "$got" = "$want" ] && grep -qe "$pat" <<<"$text"; then echo "ok   scan $*"
  else echo "FAIL scan $* (status $got): $text"; fails=$((fails + 1)); fi
}
args() {
  if grep -qe "$1" "$FAKE_LOG"; then echo "ok     sent: $1"
  else echo "FAIL   expected '$1' in: $(cat "$FAKE_LOG")"; fails=$((fails + 1)); fi
}

check 0 "^Usage: scan" --help
check 0 "^Usage: scan" -h
check 0 "^scan [0-9]" --version
check 0 "paper loaded: yes" --check
check 0 "cover open: no" -c
check 2 "unknown option" --bogus
check 2 "unknown option" -1z
check 2 "needs a value" --dpi
check 2 "50 to 600" --dpi 700
check 2 "50 to 600" --dpi=abc
check 2 "only one output name" a b
check 0 "a.pdf (1 pages)" -n a
args "ADF Duplex --mode Color --resolution 300"
check 1 "use --force" -n a
check 0 "a.pdf" --no-ocr --force a
check 0 "b.pdf" -1gnr150 b
args "ADF Front --mode Gray --resolution 150"
check 0 "c.pdf" c --single --gray --no-ocr --dpi=200
args "ADF Front --mode Gray --resolution 200"
check 0 "new dir/d e.pdf" --no-ocr --dir "$t/new dir" "d e"
check 0 "^$t/out/q.pdf\$" -nq q
check 0 "out/-x.pdf" -n -- -x
[ "$fails" = 0 ] && echo "all passed"
exit "$((fails > 0))"
