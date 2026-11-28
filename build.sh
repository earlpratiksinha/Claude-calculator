#!/bin/bash
# Builds Calculator.app from the Swift sources (needs only Apple's Command Line Tools).
set -euo pipefail
cd "$(dirname "$0")"

APP="build/Calculator.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -parse-as-library -O \
  -target "$(uname -m)-apple-macos14" \
  Sources/CalcModel.swift Sources/CalculatorApp.swift \
  -o "$APP/Contents/MacOS/Calculator"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Calculator</string>
  <key>CFBundleDisplayName</key><string>Calculator</string>
  <key>CFBundleExecutable</key><string>Calculator</string>
  <key>CFBundleIdentifier</key><string>local.simple.calculator</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST

# Ad-hoc signature so macOS will launch it locally.
codesign --force --sign - "$APP"
echo "Built $APP"
