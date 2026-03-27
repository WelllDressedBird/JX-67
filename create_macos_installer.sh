#!/bin/bash

# JX11 macOS Installer Creation Script
# Creates a single .pkg installer for VST3, AU, and Standalone formats

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_NAME="JX11"
VERSION="1.0.0"
BUILD_DIR="$SCRIPT_DIR/build/Release"
INSTALLER_DIR="$SCRIPT_DIR/installers"
TEMP_DIR="/tmp/${PROJECT_NAME}_installer_$$"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}=== Creating macOS Installer for ${PROJECT_NAME} v${VERSION} ===${NC}"

# Check if builds exist
if [ ! -d "$BUILD_DIR" ]; then
    echo -e "${YELLOW}Build directory not found. Running build_macos.sh first...${NC}"
    bash "$SCRIPT_DIR/build_macos.sh"
fi

mkdir -p "$INSTALLER_DIR"
mkdir -p "$TEMP_DIR"

FOUND_ANY=false

# Build a component pkg for each plugin format and collect them
COMPONENT_PKGS=()
COMPONENT_REFS=""

build_component_pkg() {
    local format=$1       # e.g. VST3
    local bundle=$2       # e.g. JX11.vst3
    local install_root=$3 # e.g. Library/Audio/Plug-Ins/VST3
    local bundle_path="$BUILD_DIR/$bundle"

    if [ ! -d "$bundle_path" ]; then
        echo -e "${YELLOW}  $bundle not found, skipping${NC}"
        return
    fi

    echo -e "${BLUE}  Packaging $format ($bundle)...${NC}"

    local staging="$TEMP_DIR/staging_${format}"
    mkdir -p "$staging/$install_root"
    cp -r "$bundle_path" "$staging/$install_root/"

    local pkg_path="$TEMP_DIR/${PROJECT_NAME}_${format}.pkg"

    pkgbuild \
        --root "$staging" \
        --install-location "/" \
        --identifier "com.theaudioprogrammer.${PROJECT_NAME,,}.${format,,}" \
        --version "$VERSION" \
        "$pkg_path"

    COMPONENT_PKGS+=("$pkg_path")
    COMPONENT_REFS="${COMPONENT_REFS}        <pkg-ref file=\"${PROJECT_NAME}_${format}.pkg\"/>\n"

    FOUND_ANY=true
    echo -e "${GREEN}  Done: $format${NC}"
}

echo -e "${BLUE}Building component packages...${NC}"
build_component_pkg "VST3"       "${PROJECT_NAME}.vst3"      "Library/Audio/Plug-Ins/VST3"
build_component_pkg "AU"         "${PROJECT_NAME}.component" "Library/Audio/Plug-Ins/Components"
build_component_pkg "Standalone" "${PROJECT_NAME}.app"       "Applications"

if [ "$FOUND_ANY" = false ]; then
    echo -e "${RED}No plugin formats found in $BUILD_DIR. Aborting.${NC}"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Write distribution XML
DIST_XML="$TEMP_DIR/distribution.xml"

CHOICES_XML=""
for pkg_path in "${COMPONENT_PKGS[@]}"; do
    format=$(basename "$pkg_path" .pkg | sed "s/${PROJECT_NAME}_//")
    id="com.theaudioprogrammer.${PROJECT_NAME,,}.${format,,}"
    CHOICES_XML="${CHOICES_XML}    <choice id=\"${id}\" visible=\"true\" title=\"${format}\" description=\"Install ${format} plugin\">
        <pkg-ref id=\"${id}\"/>
    </choice>
"
done

PKG_REFS_XML=""
for pkg_path in "${COMPONENT_PKGS[@]}"; do
    format=$(basename "$pkg_path" .pkg | sed "s/${PROJECT_NAME}_//")
    id="com.theaudioprogrammer.${PROJECT_NAME,,}.${format,,}"
    PKG_REFS_XML="${PKG_REFS_XML}    <pkg-ref id=\"${id}\" version=\"${VERSION}\" onConclusion=\"none\">${PROJECT_NAME}_${format}.pkg</pkg-ref>
"
done

cat > "$DIST_XML" << EOF
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
    <title>${PROJECT_NAME} ${VERSION}</title>
    <organization>com.theaudioprogrammer</organization>
    <domains enable_localSystem="true"/>
    <options customize="allow" require-scripts="false" rootVolumeOnly="true"/>
    <choices-outline>
${CHOICES_XML}    </choices-outline>
${PKG_REFS_XML}
</installer-gui-script>
EOF

# Combine into a single installer pkg
FINAL_PKG="$INSTALLER_DIR/${PROJECT_NAME}_${VERSION}_macOS.pkg"

echo -e "${BLUE}Building combined installer...${NC}"
productbuild \
    --distribution "$DIST_XML" \
    --package-path "$TEMP_DIR" \
    "$FINAL_PKG"

# Clean up
rm -rf "$TEMP_DIR"

echo -e "${GREEN}=== Installer Created Successfully ===${NC}"
echo -e "${GREEN}Location: $FINAL_PKG${NC}"
SIZE=$(du -sh "$FINAL_PKG" | cut -f1)
echo -e "${GREEN}Size: $SIZE${NC}"
