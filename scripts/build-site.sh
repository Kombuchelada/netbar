#!/usr/bin/env bash
# Assembles the project site (https://kombuchelada.github.io/netbar/) into a static directory:
# everything under site/, subdirectories included (the Kombuchelada kit is vendored in site/kit/),
# plus the images it uses from docs/images/ and assets/, copied into images/.
#   scripts/build-site.sh [out-dir]   default: build/site, which is cleared first
# Any other out-dir must be empty or not exist yet. The Pages workflow runs this and deploys
# the result. To preview it locally:
#   python3 -m http.server --bind 127.0.0.1 8000 --directory build/site
# Bash rather than zsh like the other scripts, because the Pages workflow runs it on Ubuntu.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$root/build/site}"

if [[ $# -eq 0 ]]; then
  rm -rf "$out"
elif [[ -e "$out" && -n "$(ls -A "$out")" ]]; then
  echo "$out isn't empty; pass a new or empty directory" >&2
  exit 2
fi

mkdir -p "$out/images/menubar"
cp -R "$root/site/." "$out/"
for image in icon.png social-preview.png; do
  cp "$root/docs/images/$image" "$out/images/"
done
# The menu bar symbols, rendered by scripts/render-menubar-symbols.swift.
cp "$root"/docs/images/menubar/*.png "$out/images/menubar/"
# The SVG is the header image and the favicon; icon.png covers browsers without SVG favicons.
cp "$root/assets/icon.svg" "$out/images/"
# The header and plate show the icon as a tile, edge to edge: the same SVG with its viewBox
# cropped to the rounded square (x/y 100, 824 wide), without the transparent margin around it.
sed 's/viewBox="0 0 1024 1024"/viewBox="100 100 824 824"/' "$root/assets/icon.svg" > "$out/images/icon-tile.svg"
grep -q 'viewBox="100 100 824 824"' "$out/images/icon-tile.svg" || { echo "assets/icon.svg's viewBox changed; update the crop" >&2; exit 1; }

echo "Site written to $out"
