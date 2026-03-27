#!/bin/bash

# JX11 macOS Build & Installer Script
# Builds VST3, AU, and Standalone, then creates a single .pkg installer

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_NAME="JX11"
VERSION="1.0.0"
XCODEPROJ="$SCRIPT_DIR/Builds/MacOSX/${PROJECT_NAME}.xcodeproj"
BUILD_DIR="$SCRIPT_DIR/build"
RELEASE_DIR="$BUILD_DIR/Release"
INSTALLER_DIR="$SCRIPT_DIR/installers"
TEMP_DIR="/tmp/${PROJECT_NAME}_installer_$$"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ── Build ────────────────────────────────────────────────────────────────────

echo -e "${BLUE}=== Building ${PROJECT_NAME} v${VERSION} for macOS ===${NC}"

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

xcodebuild \
    -project "$XCODEPROJ" \
    -scheme "${PROJECT_NAME} - All" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    BUILD_DIR="$BUILD_DIR" \
    CONFIGURATION_BUILD_DIR="$RELEASE_DIR"

echo -e "${GREEN}Build complete.${NC}"

# ── Package ──────────────────────────────────────────────────────────────────

echo -e "${BLUE}=== Creating macOS Installer ===${NC}"

mkdir -p "$INSTALLER_DIR"
mkdir -p "$TEMP_DIR"

COMPONENT_PKGS=()

build_component_pkg() {
    local format=$1       # e.g. VST3
    local bundle=$2       # e.g. JX11.vst3
    local install_root=$3 # e.g. Library/Audio/Plug-Ins/VST3

    local bundle_path="$RELEASE_DIR/$bundle"
    if [ ! -d "$bundle_path" ]; then
        echo -e "${YELLOW}  $bundle not found, skipping${NC}"
        return
    fi

    echo -e "${BLUE}  Packaging $format...${NC}"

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
    echo -e "${GREEN}  Done: $format${NC}"
}

build_component_pkg "VST3"       "${PROJECT_NAME}.vst3"      "Library/Audio/Plug-Ins/VST3"
build_component_pkg "AU"         "${PROJECT_NAME}.component" "Library/Audio/Plug-Ins/Components"
build_component_pkg "Standalone" "${PROJECT_NAME}.app"       "Applications"

if [ ${#COMPONENT_PKGS[@]} -eq 0 ]; then
    echo -e "${RED}No plugin formats found in $RELEASE_DIR. Aborting.${NC}"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Build distribution XML with correct structure:
#   <choices-outline> contains <line choice="id"> elements
#   <choice> elements are siblings of <choices-outline>
OUTLINE_LINES=""
CHOICE_ELEMENTS=""
PKG_REFS=""

for pkg_path in "${COMPONENT_PKGS[@]}"; do
    format=$(basename "$pkg_path" .pkg | sed "s/${PROJECT_NAME}_//")
    id="com.theaudioprogrammer.${PROJECT_NAME,,}.${format,,}"

    OUTLINE_LINES="${OUTLINE_LINES}        <line choice=\"${id}\"/>\n"

    CHOICE_ELEMENTS="${CHOICE_ELEMENTS}    <choice id=\"${id}\" visible=\"true\" title=\"${format}\" description=\"Install ${format} plugin\">
        <pkg-ref id=\"${id}\"/>
    </choice>\n"

    PKG_REFS="${PKG_REFS}    <pkg-ref id=\"${id}\" version=\"${VERSION}\" onConclusion=\"none\">${PROJECT_NAME}_${format}.pkg</pkg-ref>\n"
done

DIST_XML="$TEMP_DIR/distribution.xml"
printf "<?xml version=\"1.0\" encoding=\"utf-8\"?>
<installer-gui-script minSpecVersion=\"2\">
    <title>%s %s</title>
    <organization>com.theaudioprogrammer</organization>
    <domains enable_localSystem=\"true\"/>
    <options customize=\"allow\" require-scripts=\"false\" rootVolumeOnly=\"true\"/>
    <choices-outline>
%b    </choices-outline>
%b%b</installer-gui-script>
" "$PROJECT_NAME" "$VERSION" "$OUTLINE_LINES" "$CHOICE_ELEMENTS" "$PKG_REFS" > "$DIST_XML"

FINAL_PKG="$INSTALLER_DIR/${PROJECT_NAME}_${VERSION}_macOS.pkg"

echo -e "${BLUE}Building combined installer...${NC}"
productbuild \
    --distribution "$DIST_XML" \
    --package-path "$TEMP_DIR" \
    "$FINAL_PKG"

rm -rf "$TEMP_DIR"

echo -e "${GREEN}=== Done ===${NC}"
echo -e "${GREEN}Installer: $FINAL_PKG${NC}"
echo -e "${GREEN}Size:      $(du -sh "$FINAL_PKG" | cut -f1)${NC}"
