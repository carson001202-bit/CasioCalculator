#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
VERSION="$(tr -d '[:space:]' < VERSION)"

echo "Building Universal Binary (arm64 + x86_64) for v${VERSION}..."
swift build --disable-sandbox -c release --arch arm64 --arch x86_64
BIN_PATH="$(swift build --disable-sandbox -c release --arch arm64 --arch x86_64 --show-bin-path)/CasioCalculator"

# Generate AppIcon.icns directly
ICNS_PATH=".build/AppIcon.icns"
rm -f "$ICNS_PATH"
swift scripts/generate_icon.swift "$ICNS_PATH"

mkdir -p dist

build_bundle() {
    local app_dir="$1"
    local bundle_id="$2"
    local display_name="$3"
    local default_lang="$4"
    local zip_name="$5"

    rm -rf "$app_dir"
    mkdir -p "$app_dir/Contents/MacOS" "$app_dir/Contents/Resources"
    cp "$BIN_PATH" "$app_dir/Contents/MacOS/CasioCalculator"
    cp "$ICNS_PATH" "$app_dir/Contents/Resources/AppIcon.icns"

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
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>${default_lang}</string>
    <key>CasioDefaultLanguage</key>
    <string>${default_lang}</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

    # Strip extended attributes & apply clean ad-hoc signature binding Info.plist & Resources
    xattr -cr "$app_dir"
    codesign --force --deep --sign - "$app_dir"
    codesign --verify --deep --strict "$app_dir"

    rm -f "dist/${zip_name}"
    ditto -c -k --norsrc --keepParent "$app_dir" "dist/${zip_name}"

    echo "Built & signed $app_dir -> dist/${zip_name}"
}

build_bundle "CasioCalculator.app" "com.local.CasioCalculator" "Casio fx-991EX" "zh" "CasioCalculator-CN-v${VERSION}-macOS-universal.zip"
build_bundle "CasioCalculator-EN.app" "com.local.CasioCalculator.en" "Casio fx-991EX (EN)" "en" "CasioCalculator-EN-v${VERSION}-macOS-universal.zip"
