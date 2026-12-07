#!/bin/zsh
# Fails unless every given icon has a fully transparent top-left corner, so it doesn't sit on a
# square in the Dock, in Finder or on GitHub. Takes PNGs and .icns files (an .icns is checked
# at its largest size). A `hasAlpha: yes` from sips isn't enough: Quick Look's renders have an
# alpha channel but opaque white corners.
#
#   ./scripts/check-icon.sh <icon.png|AppIcon.icns> …
set -euo pipefail

(( $# )) || { echo "usage: ./scripts/check-icon.sh <icon.png|AppIcon.icns> …" >&2; exit 2; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Prints the alpha (0-255) of a PNG's top-left pixel. That pixel can be read straight from
# the decompressed image data: every PNG filter leaves the first pixel of the first row as is.
corner_alpha() {
  python3 -I - "$1" <<'PY'
import struct, sys, zlib
data = open(sys.argv[1], "rb").read()
if data[:8] != b"\x89PNG\r\n\x1a\n":
    sys.exit(f"{sys.argv[1]} is not a PNG")
pos, chunks = 8, {}
while pos < len(data):
    length, kind = struct.unpack(">I4s", data[pos:pos + 8])
    chunks.setdefault(kind, b"")
    chunks[kind] += data[pos + 8:pos + 8 + length]
    pos += 12 + length
_, _, depth, color = struct.unpack(">IIBB", chunks[b"IHDR"][:10])
if depth not in (8, 16):
    sys.exit(f"unsupported bit depth {depth}")
step = depth // 8
first = zlib.decompressobj().decompress(chunks[b"IDAT"], 1 + 4 * step)[1:]  # skip the filter byte
if color == 6:  # RGBA
    print(first[3 * step])
elif color == 4:  # grey + alpha
    print(first[step])
elif color == 3:  # palette: alpha from tRNS, opaque if the entry has none
    trns, index = chunks.get(b"tRNS", b""), first[0]
    print(trns[index] if index < len(trns) else 255)
else:  # no alpha channel
    print(255)
PY
}

failed=false
for icon in "$@"; do
  [[ -f "$icon" ]] || { echo "No file at $icon" >&2; exit 2; }
  png="$icon"
  if [[ "$icon" == *.icns ]]; then
    png="$work/${icon:t:r}.png"
    sips -s format png "$icon" --out "$png" >/dev/null
  fi
  alpha="$(corner_alpha "$png")"
  if [[ "$alpha" == 0 ]]; then
    echo "ok    $icon has a transparent corner"
  else
    echo "FAIL  $icon has an opaque corner (alpha $alpha of 255)"
    failed=true
  fi
done
if $failed; then exit 1; fi
