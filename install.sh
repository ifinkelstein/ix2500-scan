#!/bin/bash
# Build SANE with iX2500 support in a private folder and install the scan command.
# Override locations with PREFIX, BINDIR and SKILLDIR.
set -euo pipefail

SANE_URL="https://gitlab.com/-/project/429008/uploads/843c156420e211859e974f78f64c3ea3/sane-backends-1.4.0.tar.gz"
SANE_SHA256="f99205c903dfe2fb8990f0c531232c9a00ec9c2c66ac7cb0ce50b4af9f407a72"

PREFIX="${PREFIX:-$HOME/.local/opt/ix2500-scan}"
BINDIR="${BINDIR:-$HOME/.local/bin}"
SKILLDIR="${SKILLDIR:-$HOME/.claude/skills}"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
skill=0
force=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [--skill] [--force]

  --skill   also install the Claude Code skill
  --force   replace an existing scan command or skill
EOF
}

die() { echo "install: $*" >&2; exit 1; }

for arg in "$@"; do
  case $arg in
    --skill) skill=1 ;;
    --force) force=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

[ "$(uname)" = Darwin ] || die "this installer supports macOS only"
xcode-select -p >/dev/null 2>&1 || die "Xcode command line tools are missing; run: xcode-select --install"
command -v brew >/dev/null || die "Homebrew is missing; see https://brew.sh"
case "$PREFIX" in *" "*) die "PREFIX must not contain spaces: $PREFIX" ;; esac

missing=()
for pkg in libusb jpeg-turbo libpng pkgconf; do
  brew list --formula "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
done
command -v magick >/dev/null || missing+=(imagemagick)
command -v ocrmypdf >/dev/null || missing+=(ocrmypdf)
[ ${#missing[@]} -eq 0 ] || die "missing packages; run: brew install ${missing[*]}"

if [ "$force" = 0 ]; then
  if [ -e "$BINDIR/scan" ] && ! cmp -s "$repo/bin/scan" "$BINDIR/scan"; then
    die "$BINDIR/scan already exists; use --force to replace it"
  fi
  if [ "$skill" = 1 ] && [ -e "$SKILLDIR/scan/SKILL.md" ] \
    && ! cmp -s "$repo/skills/scan/SKILL.md" "$SKILLDIR/scan/SKILL.md"; then
    die "$SKILLDIR/scan already exists; use --force to replace it"
  fi
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "Downloading SANE 1.4.0"
curl -fsSL "$SANE_URL" -o "$work/sane.tar.gz"
echo "$SANE_SHA256  $work/sane.tar.gz" | shasum -a 256 -c - >/dev/null || die "checksum mismatch"
tar -xzf "$work/sane.tar.gz" -C "$work"
src="$work/sane-backends-1.4.0"
cp "$repo"/driver/fujitsu.c "$repo"/driver/fujitsu.h "$repo"/driver/fujitsu-scsi.h "$src/backend/"

echo "Building (takes a few minutes)"
brewdir=$(brew --prefix)
log="$work/build.log"
if ! (
  cd "$src" &&
  BACKENDS=fujitsu CPPFLAGS="-I$brewdir/include" LDFLAGS="-L$brewdir/lib" \
    ./configure --prefix="$PREFIX" --without-gphoto2 --without-snmp \
    --with-usb=yes --disable-dependency-tracking &&
  make -j"$(sysctl -n hw.ncpu)" &&
  make install
) >"$log" 2>&1; then
  tail -40 "$log" >&2
  die "build failed"
fi

echo fujitsu >"$PREFIX/etc/sane.d/dll.conf"
echo "usb 0x05ca 0x031a" >"$PREFIX/etc/sane.d/fujitsu.conf"

mkdir -p "$BINDIR"
install -m 755 "$repo/bin/scan" "$BINDIR/scan"
if [ "$PREFIX" != "$HOME/.local/opt/ix2500-scan" ]; then
  echo "Set IX2500_PREFIX=$PREFIX when running scan"
fi

if [ "$skill" = 1 ]; then
  mkdir -p "$SKILLDIR/scan"
  install -m 644 "$repo/skills/scan/SKILL.md" "$SKILLDIR/scan/SKILL.md"
  echo "Installed skill: $SKILLDIR/scan"
fi

echo "Installed: $BINDIR/scan"
case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) echo "Add $BINDIR to your PATH to run it as 'scan'" ;;
esac
