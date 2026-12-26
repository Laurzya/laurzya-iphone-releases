#!/bin/bash
A="$1/Contents/MacOS"; sw_vers; uname -m; "$A/idevice_id" --version; codesign -dv "$A/laurzya-mobile" 2>&1 | grep -E "flags|Signature"
"$A/laurzya-mobile" & P=$!
sleep 10; kill -0 $P && echo "fenêtre ouverte" || exit 1; kill $P; ls "$1/Contents/Resources/licences"
D=$(mktemp -d); cd "$D"; S=$(ls /System/Library/Desktop\ Pictures/*.heic | head -1); sips -Z 1200 -s format heic "$S" --out p.heic >/dev/null 2>&1; mv p.heic .laurzya-12.part
sips -s format jpeg -s formatOptions 92 .laurzya-12.part --out .laurzya-12.jpg; echo "sips sans extension : $?"; file .laurzya-12.jpg
