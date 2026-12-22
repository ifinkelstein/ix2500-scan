---
name: scan
description: Scan paper to searchable PDF with a Ricoh ScanSnap iX2500 on macOS using the `scan` command, without ScanSnap Home. Use when the user asks to scan a document, page, letter, contract, receipt, or form, digitize paper, or do anything with the scanner.
---

# Scan

`scan` drives a ScanSnap iX2500 over USB and writes a searchable PDF. If the command is missing, install it from https://github.com/ifinkelstein/ix2500-scan. It is usually in `~/.local/bin`.

## Workflow

1. If the user has not said paper is loaded, ask them to open the feeder flap (it is the power switch) and load it. Do not start a scan before that.
2. Run `scan [options] [name]` with a timeout of several minutes; a long stack plus OCR is slow.
3. Report the path and page count it prints, and any WARNING line.
4. If the user asked about the content, or the scan matters, open the PDF and check that the pages are readable and complete.

Default: double-sided, color, 300 dpi, OCR on, blank pages dropped, saved to `~/Downloads/scan-<timestamp>.pdf`.

## Options

- `-d`, `--dir DIR` output folder (or set `SCAN_DIR`)
- `-1`, `--single` single-sided; use it for originals printed on one side
- `-g`, `--gray` grayscale
- `-r`, `--dpi DPI` resolution, 50-600
- `-b`, `--keep-blank` keep blank pages
- `-n`, `--no-ocr` no OCR
- `-f`, `--force` replace an existing file; only when the user asks for that
- `-o`, `--open` open the PDF when done
- `-q`, `--quiet` print only the PDF path
- `-c`, `--check` show whether the scanner is connected, without scanning
- `-V`, `--version` and `-h`, `--help`

Exit status: 0 success, 1 failure or incomplete scan, 2 bad usage. Without `--force` it never overwrites an existing file. Pick a descriptive name when the user says what the document is.

## Troubleshooting

- "ScanSnap Home is running": it holds the scanner. Ask the user before quitting it, including its menu bar icon.
- "scanner not found": the flap is closed, the scanner is asleep, or the USB cable is unplugged.
- "out of documents": the feeder is empty.
- Paper jam: ask the user to open the cover, clear the paper and reload. The PDF may hold only the pages scanned before the jam.
- A blank back was kept: ink showing through from the front counts as content. Use `-1`.
- The scanner's own Scan button does not work with this command.
- Touchscreen stuck on "Scanning...": ask the user to close and reopen the flap.

## Limits

- USB only, not WiFi.
- Tested double-sided in color at 300 dpi and gray at 150 and 600 dpi. Check the pages when using other settings.
