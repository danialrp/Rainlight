#!/bin/bash
set -eu
cd "$(dirname "$0")"
bundle="${1:-$PWD/Rainlight.app}"
app="$bundle/Contents"
mkdir -p "$app/MacOS" "$app/Resources" ../scratch/live
cp Sources/*.metal "$app/Resources/"
cp Assets/Mantle.png Assets/Art.png Assets/Corvid.png Assets/Serpent.png "$app/Resources/"
cp ../base/v05/Plate-3840.png "$app/Resources/Plate.png"
cp ../base/v05/Empty.png "$app/Resources/Behind.png"
cp ../base/v05/Reveal.png "$app/Resources/"
cp ../base/v06/Props.png "$app/Resources/"
cp Sources/Info.plist "$app/"
xcrun swiftc -swift-version 5 -O -j 5 -module-cache-path ../scratch/live/v612/Modules Sources/*.swift -o "$app/MacOS/Rainlight"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
