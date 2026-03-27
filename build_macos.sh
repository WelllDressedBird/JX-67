#!/bin/bash

# JX11 macOS Build Script
# Builds VST3, AU, and Standalone plugin formats

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_NAME="JX11"
XCODEPROJ="$SCRIPT_DIR/Builds/MacOSX/${PROJECT_NAME}.xcodeproj"
BUILD_DIR="$SCRIPT_DIR/build"
INSTALL_DIR="$BUILD_DIR/Release"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Building JX11 for macOS ===${NC}"

# Clean previous builds
echo -e "${BLUE}Cleaning previous builds...${NC}"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Build VST3
echo -e "${BLUE}Building VST3 plugin...${NC}"
xcodebuild -project "$XCODEPROJ" \
    -scheme "${PROJECT_NAME} - VST3" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    BUILD_DIR="$BUILD_DIR" \
    CONFIGURATION_BUILD_DIR="$INSTALL_DIR"

# Build AU
echo -e "${BLUE}Building AU plugin...${NC}"
xcodebuild -project "$XCODEPROJ" \
    -scheme "${PROJECT_NAME} - AU" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    BUILD_DIR="$BUILD_DIR" \
    CONFIGURATION_BUILD_DIR="$INSTALL_DIR"

# Build Standalone
echo -e "${BLUE}Building Standalone application...${NC}"
xcodebuild -project "$XCODEPROJ" \
    -scheme "${PROJECT_NAME} - Standalone Plugin" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    BUILD_DIR="$BUILD_DIR" \
    CONFIGURATION_BUILD_DIR="$INSTALL_DIR"

echo -e "${GREEN}=== Build Complete ===${NC}"
echo -e "${GREEN}Built artifacts:${NC}"
find "$INSTALL_DIR" -maxdepth 1 -type d | tail -n +2 | while read -r item; do
    echo "  - $(basename "$item")"
done
