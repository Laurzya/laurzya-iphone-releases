#!/bin/bash
# Outils libres livrés avec Laurzya Mobile sur OpenBSD et FreeBSD, compilés depuis Linux à partir des sources officielles
# et des correctifs du dossier « correctifs ».
#   usage : construire.sh openbsd|freebsd <dossier de travail neuf> <racine du système>
# <racine du système> : /usr/include, /usr/lib et /usr/local d'un OpenBSD 8.0 ou FreeBSD 15.1 (avec libzip, openssl, et sur FreeBSD libimobiledevice).
# Il faut : clang 20 (OpenBSD) ou clang (FreeBSD), lld, autoconf, automake, libtool, pkg-config, curl, rust 1.98.1 (et rust-src pour OpenBSD).
# Résultat : <dossier de travail>/outils/{bin,lib}, à donner à fabriquer-pkg.sh par OUTILS=.
set -euo pipefail
OS=$1; ICI=$(cd "$(dirname "$0")" && pwd); mkdir "$2"; W=$(cd "$2" && pwd); S=$(cd "$3" && pwd)
mkdir -p "$W/src" "$W/pc" "$W/p/lib" "$W/outils/bin"; P=$W/p
if [ "$OS" = openbsd ]; then H=x86_64-unknown-openbsd8.0 K=clang-20 KK=clang++-20; else H=x86_64-unknown-freebsd15.1 K=clang KK=clang++; fi

get() { # dossier adresse version commit
  git init -q "$W/src/$1"; git -C "$W/src/$1" fetch -q --depth 1 "$2" "$4"
  git -C "$W/src/$1" -c advice.detachedHead=false checkout -q FETCH_HEAD
  if [ -f "$ICI/correctifs/$1.patch" ]; then git -C "$W/src/$1" apply "$ICI/correctifs/$1.patch"; fi
}
G=https://github.com/libimobiledevice
get netmuxd https://github.com/jkcoxson/netmuxd v0.4.4 acc30c0832c1ba888981024eda5e53d7f752240d
get ideviceinstaller $G/ideviceinstaller 1.2.0 1762d5f12fc590b48877aac644ba3bccb72f33f9
if [ "$OS" = openbsd ]; then
  get libusb https://github.com/libusb/libusb 1.0.30+ b8e24e79a9775ded9ecda03d0d843651725640ab
  get libplist $G/libplist 2.9.0 aae32844f2d4db2e19eab077abe9cc6ce0f6f16e
  get libimobiledevice-glue $G/libimobiledevice-glue 1.3.3 ecc0f1ba4fca96f3d7ef060b6c53f2e0bcfe829f
  get libusbmuxd $G/libusbmuxd 2.1.1 adf9c22b9010490e4b55eaeb14731991db1c172c
  get libtatsu $G/libtatsu 1.2.0 a4b1627ad28e5e959af438fe5b85f9591141ba85
  get libimobiledevice $G/libimobiledevice 1.4.0 149f7623c672c1fa73122c7119a12bfc0012f2ac
  get usbmuxd $G/usbmuxd 1.1.1.69 78a75a31a6c016782a7aeb82cc14b331a7adbc83
fi
# socket-pktinfo 0.4.2 (crates.io), corrigé pour OpenBSD ; netmuxd le prend à côté de lui.
curl -fsSL -o "$W/pktinfo.crate" https://static.crates.io/crates/socket-pktinfo/socket-pktinfo-0.4.2.crate
echo "512f5c35377cf69f350b106df2366c3a1df6bd01b047a7a58c8390b70d28838d  $W/pktinfo.crate" | sha256sum -c --quiet
tar xzf "$W/pktinfo.crate" -C "$W/src"; mv "$W/src/socket-pktinfo-0.4.2" "$W/src/socket-pktinfo"
patch -s -d "$W/src/socket-pktinfo" -p1 < "$ICI/correctifs/socket-pktinfo.patch"

export CC="$K --target=$H --sysroot=$S -fuse-ld=lld -Wno-unused-command-line-argument" CXX="$KK --target=$H --sysroot=$S -fuse-ld=lld -Wno-unused-command-line-argument"
export AR=ar RANLIB=ranlib STRIP=strip LDFLAGS="-L$S/usr/local/lib -Wl,--allow-shlib-undefined"
export CFLAGS="-O2 -fvisibility=default -fstack-protector-strong -ffile-prefix-map=$W=. -ffile-prefix-map=$S=. -I$S/usr/local/include"
export PKG_CONFIG_SYSROOT_DIR= PKG_CONFIG_LIBDIR=$W/pc:$P/lib/pkgconfig
for f in "$S"/usr/lib/pkgconfig/*.pc "$S"/usr/libdata/pkgconfig/*.pc "$S"/usr/local/lib/pkgconfig/*.pc "$S"/usr/local/libdata/pkgconfig/*.pc; do
  [ ! -f "$f" ] || sed -E "s#(=| |-I|-L)/usr#\1$S/usr#g" "$f" > "$W/pc/$(basename "$f")"
done
[ "$OS" = freebsd ] || rm -f "$W"/pc/lib{plist,imobiledevice,usbmuxd,tatsu,usb}*.pc

auto() { # nom version options
  local n=$1 v=$2; shift 2; echo "$v" > "$W/src/$n/.tarball-version"
  (cd "$W/src/$n"; NOCONFIGURE=1 ./autogen.sh; ./configure --host=$H --prefix="$P" --disable-shared --enable-static --with-pic "$@"; make -j4; make install) > "$W/$n.log" 2>&1 || { tail -30 "$W/$n.log"; exit 1; }
  echo "ok $n"
}
if [ "$OS" = openbsd ]; then
  auto libusb 1.0.30 --disable-udev
  auto libplist 2.9.0 --without-cython
  auto libimobiledevice-glue 1.3.3
  auto libusbmuxd 2.1.1
  auto libtatsu 1.2.0
  auto libimobiledevice 1.4.0 --without-cython --without-readline
  auto usbmuxd 1.1.1.69 --without-systemd --without-udev
  for p in idevice_id idevicepair ideviceinfo idevicediagnostics idevicebackup2; do cp "$P/bin/$p" "$W/outils/bin/"; done
  cp "$P/sbin/usbmuxd" "$W/outils/bin/"
  # Bibliothèques partagées : l'application s'en sert, et tu peux les remplacer par les tiennes (LGPL).
  # libtool ne sait pas les faire pour OpenBSD depuis Linux : elles sont assemblées ici.
  mkdir "$W/outils/lib"; cd "$W/outils/lib"
  so() { # nom version bibliothèques
    local n=$1 v=$2; shift 2
    $CC -shared -Wl,--as-needed -Wl,-z,defs -Wl,-rpath,/usr/local/libexec/laurzya-mobile/lib -L. -L"$S/usr/local/lib" -Wl,-soname,"lib$n.so.$v" -o "lib$n.so.$v" \
      -Wl,--whole-archive "$P/lib/lib$n.a" -Wl,--no-whole-archive "$@" -lpthread -lm -lc
    ln -s "lib$n.so.$v" "lib$n.so"
  }
  so plist-2.0 9.0
  so imobiledevice-glue-1.0 3.0 -lplist-2.0 -lssl -lcrypto
  so usbmuxd-2.0 7.0 -limobiledevice-glue-1.0 -lplist-2.0
  so imobiledevice-1.0 6.0 -lusbmuxd-2.0 -limobiledevice-glue-1.0 -lplist-2.0 "$P/lib/libtatsu.a" -lssl -lcrypto -lcurl
  cd "$W"
fi
auto ideviceinstaller 1.2.0
cp "$P/bin/ideviceinstaller" "$W/outils/bin/"
# libtool inscrit le dossier de compilation : remplacé par /usr/local/lib, même longueur.
SYS="$S/usr/local/lib" perl -0777 -pi -e 's{\Q$ENV{SYS}\E}{"/usr/local/lib" . ("\0" x (length($ENV{SYS}) - 14))}ge' "$W/outils/bin/ideviceinstaller"

T=x86_64-unknown-$OS; V=${T//-/_}
printf '#!/bin/sh\nexec clang --target=%s --sysroot=%s -fuse-ld=lld -Wl,--allow-shlib-undefined "$@"\n' "$H" "$S" > "$W/lien.sh"; chmod +x "$W/lien.sh"
E=(); [ "$OS" = freebsd ] || { E=(-Zbuild-std=std,panic_abort); export RUSTC_BOOTSTRAP=1; }
export "CC_$V=clang" "CFLAGS_$V=--target=$H --sysroot=$S" "AR_$V=ar" "CARGO_TARGET_${V^^}_LINKER=$W/lien.sh" RUSTFLAGS="--remap-path-prefix=$HOME=. --remap-path-prefix=$W=."
unset CC CXX CFLAGS LDFLAGS AR RANLIB
(cd "$W/src/netmuxd"; CARGO_TARGET_DIR="$W/t" cargo +1.98.1 build --release --bin netmuxd --target "$T" "${E[@]}") > "$W/netmuxd.log" 2>&1 || { tail -30 "$W/netmuxd.log"; exit 1; }
cp "$W/t/$T/release/netmuxd" "$W/outils/bin/"; echo "ok netmuxd"
"$(command -v llvm-strip-20 || command -v llvm-strip)" "$W"/outils/bin/*
[ "$OS" = freebsd ] || "$(command -v llvm-strip-20 || command -v llvm-strip)" --strip-debug "$W"/outils/lib/*.so.*
if strings -a "$W"/outils/bin/* $([ "$OS" = freebsd ] || echo "$W"/outils/lib/*.so.*) | grep -F -e "$W" -e "$S"; then echo "dossier de compilation dans un programme"; exit 1; fi
ls -l "$W"/outils/*
