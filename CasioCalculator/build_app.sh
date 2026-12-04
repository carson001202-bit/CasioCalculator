#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
VERSION="0.1-pre-release"

swift build --disable-sandbox -c release

build_bundle() {
    local app_dir="$1"
    local bundle_id="$2"
    local display_name="$3"
    local default_lang="$4"

    rm -rf "$app_dir"
    mkdir -p "$app_dir/Contents/MacOS" "$app_dir/Contents/Resources"
    cp ".build/release/CasioCalculator" "$app_dir/Contents/MacOS/CasioCalculator"

    cat > "$app_dir/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>CasioCalculator</string>
    <key>CFBundleIdentifier</key>
    <string>${bundle_id}</string>
    <key>CFBundleName</key>
    <string>${display_name}</string>
    <key>CFBundleDisplayName</key>
    <string>${display_name}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>0.1</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>${default_lang}</string>
    <key>CasioDefaultLanguage</key>
    <string>${default_lang}</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST
    echo "Built $app_dir ($VERSION, lang=$default_lang) successfully."
}

build_bundle "CasioCalculator.app" "com.local.CasioCalculator" "Casio fx-991EX" "zh"
build_bundle "CasioCalculator-EN.app" "com.local.CasioCalculator.en" "Casio fx-991EX (EN)" "en"
