#!/bin/bash
# Place les outils libres pour Mac là où Tauri les attend (src-tauri/bin). Ils sont compilés dans le dépôt public
# laurzya-iphone-releases (outils-mac/construire.sh) ; l'empreinte doit correspondre.
#   bash scripts/outils-mac.sh [archive déjà téléchargée]
set -euo pipefail
cd "$(dirname "$0")/../src-tauri"
SHA=4fa34a065632803c430cd4e1b184a202f256574b4677bde4636be7d49225fc8d
F="${1:-$(mktemp -d)/outils.tar.xz}"
[ -n "${1:-}" ] || curl -fsSL --retry 3 -o "$F" https://github.com/Laurzya/laurzya-iphone-releases/releases/download/outils-mac/laurzya-outils-mac.tar.xz
echo "$SHA  $F" | shasum -a 256 -c -
rm -rf bin/mac; mkdir -p bin/mac/lib; tar xJf "$F" -C bin/mac
for t in bin/mac/bin/*; do for a in x86_64 aarch64 universal; do cp "$t" "bin/$(basename "$t")-$a-apple-darwin"; done; done
ln -s ../Frameworks/libimobiledevice-1.0.6.dylib bin/mac/lib/libimobiledevice-1.0.dylib
ln -s ../Frameworks/libplist-2.0.12.dylib bin/mac/lib/libplist-2.0.dylib
