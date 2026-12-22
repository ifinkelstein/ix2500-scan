# ix2500-scan

Scan from a Ricoh ScanSnap iX2500 straight to a searchable PDF on macOS, without ScanSnap Home.

    scan                    # double-sided color, saved to ~/Downloads
    scan -d ~/Documents tax-form
    scan --single --gray letter

## Install

Needs [Homebrew](https://brew.sh) and the Xcode command line tools.

    brew install libusb jpeg-turbo libpng pkgconf imagemagick ocrmypdf
    git clone https://github.com/ifinkelstein/ix2500-scan
    cd ix2500-scan
    ./install.sh            # add --skill for the Claude Code skill

This builds SANE 1.4.0 in `~/.local/opt/ix2500-scan` and puts `scan` in `~/.local/bin`. It does not use sudo or touch any other SANE install.

## Use

Quit ScanSnap Home, open the feeder flap, load paper and run `scan`. Run `scan --help` for all options and `scan --check` to see whether the scanner is connected.

Blank pages are dropped unless you pass `-b`. A blank back with ink showing through from the front may be kept; use `-1` for single-sided originals.

## Claude Code skill

`./install.sh --skill` copies `skills/scan` to `~/.claude/skills/scan`. Then load paper and ask Claude to scan it.

## Tested

One iX2500 (firmware 0W00) over USB, macOS 15 on Apple Silicon, double-sided:

- Color at 300 dpi
- Gray at 150 dpi, and at 600 dpi with a 9-sheet stack

Not tested: WiFi, Intel Macs, black-and-white mode, other resolutions, the iX2400. A paper jam was reported once, after jobs were stopped with sheets still loaded.

## Credits and license

The iX2500 support is not mine. `driver/` holds unmodified files from [SANE merge request !1058](https://gitlab.com/sane-project/backends/-/merge_requests/1058) by Natalie Boedecker, commit `5a277694`, based on the SANE `fujitsu` backend by m. allan noah and others. Once a SANE release includes that work, this private build will not be needed.

GPL-2.0-or-later, see `COPYING`. The driver files also carry the SANE linking exception described in their headers.

The script, installer and skill were written with Claude Code.
