#!/bin/bash
# Image disque à partir de l'application compilée (sur un Mac) : out/laurzya-mobile_<version>_universal.dmg
set -euo pipefail
cd "$(dirname "$0")/.."
V=$(node -p "require('./src-tauri/tauri.conf.json').version"); A="dmg/Laurzya Mobile.app"
rm -rf dmg out; mkdir dmg out; ditto src-tauri/target/universal-apple-darwin/release/bundle/macos/*.app "$A"
codesign --verify --deep --strict "$A"
for f in "$A"/Contents/MacOS/* "$A"/Contents/Frameworks/*; do lipo "$f" -verify_arch x86_64 arm64; done
[ "$(otool -l "$A/Contents/MacOS/laurzya-mobile" | grep -c '@executable_path/../Frameworks')" -ge 1 ]
ln -s /Applications dmg/Applications
hdiutil create -quiet -volname "Laurzya Mobile" -srcfolder dmg -format ULMO "out/laurzya-mobile_${V}_universal.dmg"
ls -l out; shasum -a 256 out/*
