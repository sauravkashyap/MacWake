#!/bin/zsh
set -euo pipefail

APP_NAME="MacWake"
BUILD_DIR="build"

SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"

OUT_APP="${BUILD_DIR}/${APP_NAME}.app"
OUT_BIN="${OUT_APP}/Contents/MacOS/${APP_NAME}"
OUT_INFO_PLIST="${OUT_APP}/Contents/Info.plist"
OUT_RESOURCES_DIR="${OUT_APP}/Contents/Resources"

mkdir -p "${OUT_BIN:h}" "${BUILD_DIR}"

# Package the provided `macwake.png` as the Finder app icon.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_ICON="${SCRIPT_DIR}/macwake.png"

ICONSET_DIR="${BUILD_DIR}/macwake.iconset"
ICON_OUT_ICNS="${BUILD_DIR}/macwake.icns"

if [[ -f "${SRC_ICON}" ]]; then
  rm -rf "${ICONSET_DIR}" "${ICON_OUT_ICNS}" || true
  mkdir -p "${ICONSET_DIR}"

  # Create required icon sizes for iconutil.
  sips -z 16 16   "${SRC_ICON}" --out "${ICONSET_DIR}/icon_16x16.png" >/dev/null
  sips -z 32 32   "${SRC_ICON}" --out "${ICONSET_DIR}/icon_16x16@2x.png" >/dev/null
  sips -z 32 32   "${SRC_ICON}" --out "${ICONSET_DIR}/icon_32x32.png" >/dev/null
  sips -z 64 64   "${SRC_ICON}" --out "${ICONSET_DIR}/icon_32x32@2x.png" >/dev/null
  sips -z 128 128 "${SRC_ICON}" --out "${ICONSET_DIR}/icon_128x128.png" >/dev/null
  sips -z 256 256 "${SRC_ICON}" --out "${ICONSET_DIR}/icon_128x128@2x.png" >/dev/null
  sips -z 256 256 "${SRC_ICON}" --out "${ICONSET_DIR}/icon_256x256.png" >/dev/null
  sips -z 512 512 "${SRC_ICON}" --out "${ICONSET_DIR}/icon_256x256@2x.png" >/dev/null
  sips -z 512 512 "${SRC_ICON}" --out "${ICONSET_DIR}/icon_512x512.png" >/dev/null
  sips -z 1024 1024 "${SRC_ICON}" --out "${ICONSET_DIR}/icon_512x512@2x.png" >/dev/null

  cat > "${ICONSET_DIR}/Contents.json" <<'EOF'
{
  "images" : [
    { "idiom" : "mac", "size" : "16x16", "scale" : "1x", "filename" : "icon_16x16.png" },
    { "idiom" : "mac", "size" : "16x16", "scale" : "2x", "filename" : "icon_16x16@2x.png" },
    { "idiom" : "mac", "size" : "32x32", "scale" : "1x", "filename" : "icon_32x32.png" },
    { "idiom" : "mac", "size" : "32x32", "scale" : "2x", "filename" : "icon_32x32@2x.png" },
    { "idiom" : "mac", "size" : "128x128", "scale" : "1x", "filename" : "icon_128x128.png" },
    { "idiom" : "mac", "size" : "128x128", "scale" : "2x", "filename" : "icon_128x128@2x.png" },
    { "idiom" : "mac", "size" : "256x256", "scale" : "1x", "filename" : "icon_256x256.png" },
    { "idiom" : "mac", "size" : "256x256", "scale" : "2x", "filename" : "icon_256x256@2x.png" },
    { "idiom" : "mac", "size" : "512x512", "scale" : "1x", "filename" : "icon_512x512.png" },
    { "idiom" : "mac", "size" : "512x512", "scale" : "2x", "filename" : "icon_512x512@2x.png" }
  ],
  "info" : {
    "version" : 1,
    "author" : "xcode"
  }
}
EOF

  mkdir -p "${OUT_RESOURCES_DIR}"
  # Fallback: Finder sometimes accepts PNG directly for CFBundleIconFile.
  cp "${SRC_ICON}" "${OUT_RESOURCES_DIR}/macwake.png"

  # Best-effort: also try to generate a proper .icns (Finder prefers this).
  if iconutil -c icns "${ICONSET_DIR}" -o "${ICON_OUT_ICNS}"; then
    cp "${ICON_OUT_ICNS}" "${OUT_RESOURCES_DIR}/macwake.icns"
  fi
fi

# Build a small GUI app bundle without Xcode.
# If Apple framework symbols change, we may need to tweak frameworks/imports.
swiftc \
  -sdk "${SDK_PATH}" \
  -target arm64-apple-macosx26.0 \
  -o "${OUT_BIN}" \
  main.swift AppDelegate.swift PowerAssertionManager.swift \
  -framework Cocoa \
  -framework AppKit \
  -framework IOKit \
  -framework Foundation

cp Info.plist "${OUT_INFO_PLIST}"

echo "Built: ${OUT_APP}"

