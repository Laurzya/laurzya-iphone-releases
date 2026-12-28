#!/bin/bash
# Outils libres utilisés par Laurzya Mobile sur Mac, compilés sans modification depuis les sources officielles,
# pour Intel et Apple Silicon (macOS 12 et plus).   usage : construire.sh <dossier de travail>
set -euo pipefail
W="$1"; mkdir -p "$W/src" "$W/out/Frameworks" "$W/out/bin" "$W/out/licences"; W=$(cd "$W" && pwd)
export MACOSX_DEPLOYMENT_TARGET=12.0 LIBTOOLIZE=glibtoolize
get() { # dossier adresse étiquette commit
  git -c advice.detachedHead=false clone -q --depth 1 -b "$3" "$2" "$W/src/$1"
  [ "$(git -C "$W/src/$1" rev-parse HEAD)" = "$4" ] || { echo "commit inattendu pour $1"; exit 1; }
  for l in COPYING COPYING.LESSER LICENSE LICENSE.txt; do [ -f "$W/src/$1/$l" ] && cp "$W/src/$1/$l" "$W/out/licences/$1-$l"; done
  echo "$1 $3 $2 $4" >> "$W/out/licences/SOURCES.txt"
}
G=https://github.com/libimobiledevice
get openssl https://github.com/openssl/openssl openssl-3.5.10 938b2b47eb2a7c2d12fd0f23aa14b560249883ca
get libzip https://github.com/nih-at/libzip v1.11.4 6f8a0cdd24a0dc6cce9dac4a7679da784ab124ea
get libplist $G/libplist 2.9.0 aae32844f2d4db2e19eab077abe9cc6ce0f6f16e
get libimobiledevice-glue $G/libimobiledevice-glue 1.3.3 ecc0f1ba4fca96f3d7ef060b6c53f2e0bcfe829f
get libusbmuxd $G/libusbmuxd 2.1.1 adf9c22b9010490e4b55eaeb14731991db1c172c
get libtatsu $G/libtatsu 1.2.0 a4b1627ad28e5e959af438fe5b85f9591141ba85
get libimobiledevice $G/libimobiledevice 1.4.0 149f7623c672c1fa73122c7119a12bfc0012f2ac
get ideviceinstaller $G/ideviceinstaller 1.2.0 1762d5f12fc590b48877aac644ba3bccb72f33f9
for r in libplist libimobiledevice-glue libusbmuxd libtatsu libimobiledevice ideviceinstaller; do (cd "$W/src/$r"; NOCONFIGURE=1 ./autogen.sh >"$W/$r.log" 2>&1 || { tail -30 "$W/$r.log"; exit 1; }); done

one() { # architecture
  local A=$1 P="$W/$1" B="$W/build-$1" H; mkdir -p "$B"
  H=$([ "$A" = arm64 ] && echo aarch64-apple-darwin || echo x86_64-apple-darwin)
  export PKG_CONFIG_LIBDIR="$P/lib/pkgconfig" PKG_CONFIG_PATH=""
  mkdir "$B/openssl"; (cd "$B/openssl"; "$W/src/openssl/Configure" "darwin64-$([ "$A" = arm64 ] && echo arm64 || echo x86_64)-cc" --prefix="$P" --libdir=lib shared no-tests no-apps no-docs no-legacy no-engine >/dev/null; make -j4 >/dev/null 2>&1; make install_sw >/dev/null 2>&1)
  cmake -S "$W/src/libzip" -B "$B/libzip" -DCMAKE_INSTALL_PREFIX="$P" -DCMAKE_OSX_ARCHITECTURES="$A" -DBUILD_SHARED_LIBS=OFF -DENABLE_BZIP2=OFF -DENABLE_LZMA=OFF -DENABLE_ZSTD=OFF -DENABLE_COMMONCRYPTO=OFF -DENABLE_GNUTLS=OFF -DENABLE_MBEDTLS=OFF -DENABLE_OPENSSL=OFF -DBUILD_TOOLS=OFF -DBUILD_REGRESS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOC=OFF -DBUILD_OSSFUZZ=OFF >/dev/null
  cmake --build "$B/libzip" -j4 >/dev/null; cmake --install "$B/libzip" >/dev/null
  for r in libplist libimobiledevice-glue libusbmuxd libtatsu libimobiledevice ideviceinstaller; do
    mkdir "$B/$r"; (cd "$B/$r"
      x=(); [ $r = libplist ] && x=(--without-cython); [ $r = libimobiledevice ] && x=(--without-cython --without-readline)
      "$W/src/$r/configure" --host=$H --prefix="$P" --disable-static --enable-shared "${x[@]+"${x[@]}"}" CC="clang -arch $A" CXX="clang++ -arch $A" CFLAGS="-Os" LDFLAGS="-Wl,-headerpad_max_install_names" libcurl_CFLAGS=" " libcurl_LIBS="-lcurl" LIBS="$([ $r = ideviceinstaller ] && echo -lz)"
      make -j4; make install) >"$W/$A-$r.log" 2>&1 || { tail -40 "$W/$A-$r.log"; exit 1; }
  done
}
one arm64 & a=$!; one x86_64 & b=$!; wait $a; wait $b

fix() { # rend un fichier indépendant de son dossier de compilation
  for d in $(otool -L "$1" | awk 'NR>1{print $1}' | grep "^$W/" | sort -u); do install_name_tool -change "$d" "@rpath/$(basename "$d")" "$1"; done
}
libs="libcrypto.3 libssl.3 libplist-2.0 libimobiledevice-glue-1.0 libusbmuxd-2.0 libtatsu libimobiledevice-1.0"
for A in arm64 x86_64; do
  mkdir -p "$W/fin-$A"
  for l in $libs; do f=$(ls "$W/$A/lib/" | grep -E "^${l//./\\.}(\.[0-9]+)*\.dylib$" | sort | head -1)
    # le nom inscrit dans la bibliothèque, celui que les autres demandent
    n=$(basename "$(otool -D "$W/$A/lib/$f" | tail -1)"); cp -L "$W/$A/lib/$n" "$W/fin-$A/$n"; chmod u+w "$W/fin-$A/$n"; fix "$W/fin-$A/$n"; install_name_tool -id "@rpath/$n" "$W/fin-$A/$n"; done
  for t in idevice_id ideviceinfo idevicepair idevicediagnostics idevicebackup2 ideviceinstaller; do cp "$W/$A/bin/$t" "$W/fin-$A/$t"; fix "$W/fin-$A/$t"; install_name_tool -add_rpath @executable_path/../Frameworks "$W/fin-$A/$t"; done
done
for f in "$W"/fin-arm64/*; do n=$(basename "$f"); d=$([ "${n%.dylib}" = "$n" ] && echo bin || echo Frameworks)
  lipo -create "$f" "$W/fin-x86_64/$n" -output "$W/out/$d/$n"; strip -x "$W/out/$d/$n" 2>/dev/null || true; codesign -f -s - "$W/out/$d/$n"; done
mkdir "$W/out/include"; cp -R "$W/arm64/include/libimobiledevice" "$W/arm64/include/plist" "$W/out/include/"
if otool -L "$W"/out/bin/* "$W"/out/Frameworks/*.dylib | grep -E "^[[:space:]]+($W|/opt/homebrew|/usr/local)"; then echo "dépendance extérieure"; exit 1; fi
for f in "$W"/out/bin/* "$W"/out/Frameworks/*.dylib; do lipo "$f" -verify_arch arm64 x86_64; echo "$(basename "$f") $(vtool -show-build "$f" | grep -m1 minos)"; done
tar -C "$W/out" -cJf "$W/laurzya-outils-mac.tar.xz" .
ls -l "$W/laurzya-outils-mac.tar.xz"; shasum -a 256 "$W/laurzya-outils-mac.tar.xz"
