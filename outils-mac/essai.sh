#!/bin/bash
# Les outils démarrent-ils sur ce Mac ? Et ce que l'appli demande à macOS, répond-il comme prévu ?
O="$1"; D=$(mktemp -d); cd "$D"; sw_vers; uname -m
for t in "$O"/bin/*; do echo "== $(basename "$t")"; "$t" --version 2>&1 | head -2; done
"$O/bin/idevice_id" -l; echo "idevice_id : $?"; "$O/bin/idevice_id" --network; echo "réseau : $?"
"$O/bin/idevicepair" -u 00008110-001A2B3C4D5E801E validate; "$O/bin/idevicebackup2" -u 00008110-001A2B3C4D5E801E info . ; ls -l /var/run/usbmuxd
S=$(ls /System/Library/Desktop\ Pictures/*.heic | head -1); echo "$S"; sips -Z 1200 -s format heic "$S" --out p.heic >/dev/null
echo "== sips"; time sips -s format jpeg -s formatOptions 92 p.heic --out p.jpg; time sips -Z 256 -s format jpeg p.heic --out t.jpg; echo x > faux.heic; sips -s format jpeg faux.heic --out f.jpg; echo "sips sur un faux : $?"; ls -l
echo "== qlmanage"; time qlmanage -t -s 256 -o . p.heic 2>&1 | tail -3; ls
echo "== réseau"; ifconfig | grep -E "^[a-z]|inet "
echo "== usb"; ioreg -a -r -c IOUSBHostDevice | head -40; ioreg -a -r -c AppleUSBDevice | head -5
echo "== adb"; curl -fsSLO https://dl.google.com/android/repository/platform-tools_r37.0.4-darwin.zip; shasum -a 256 platform-tools*.zip; unzip -q platform-tools*.zip; ls platform-tools; lipo -archs platform-tools/adb; otool -L platform-tools/adb; platform-tools/adb version; codesign -dv platform-tools/adb 2>&1 | head -5
defaults read -g AppleLanguages; defaults read -g AppleInterfaceStyle; which stdbuf python3
