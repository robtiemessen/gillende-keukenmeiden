#!/bin/zsh
# Tekent icoon en voorbeeldbeelden op de Mac, zonder simulator. Gebruik: Tools/preview.sh [uitvoermap]
set -e
cd "${0:a:h}/.."
out=${1:-build/preview}; mkdir -p "$out"
A=GillendeKeukenmeiden
xcrun --sdk macosx swiftc -O -swift-version 5 -o "$out/preview" Tools/main.swift $A/Sim/*.swift $A/Render/*.swift $A/Audio/Synth.swift
"$out/preview" "$out" "$A/Assets.xcassets/AppIcon.appiconset/icon.png"
