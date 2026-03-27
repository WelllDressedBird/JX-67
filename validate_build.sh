#!/bin/bash

# JX11 Build Validation Script
# Checks that all necessary components are present and valid

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== JX11 Build Validation ===${NC}\n"

ERRORS=0
WARNINGS=0

# Function to check file existence
check_file() {
    local file=$1
    local description=$2
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $description"
    else
        echo -e "${RED}✗${NC} $description: NOT FOUND"
        ((ERRORS++))
    fi
}

# Function to check directory existence
check_dir() {
    local dir=$1
    local description=$2
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓${NC} $description"
    else
        echo -e "${RED}✗${NC} $description: NOT FOUND"
        ((ERRORS++))
    fi
}

# Function to check command exists
check_command() {
    local cmd=$1
    local description=$2
    if command -v "$cmd" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $description"
    else
        echo -e "${YELLOW}!${NC} $description: NOT INSTALLED"
        ((WARNINGS++))
    fi
}

echo -e "${BLUE}Checking Project Files:${NC}"
check_file "$SCRIPT_DIR/JX11.jucer" "Project file (JX11.jucer)"
check_file "$SCRIPT_DIR/CMakeLists.txt" "CMake configuration"
check_dir "$SCRIPT_DIR/Source" "Source directory"
check_dir "$SCRIPT_DIR/Builds/MacOSX" "macOS build directory"
echo ""

echo -e "${BLUE}Checking Build Scripts:${NC}"
check_file "$SCRIPT_DIR/build_macos.sh" "macOS build script"
check_file "$SCRIPT_DIR/create_macos_installer.sh" "macOS installer script"
check_file "$SCRIPT_DIR/build_windows_cross.sh" "Windows cross-compilation script"
check_file "$SCRIPT_DIR/JX11_Installer.nsi" "Windows NSIS installer script"
check_file "$SCRIPT_DIR/BUILD_GUIDE.md" "Build documentation"
echo ""

echo -e "${BLUE}Checking Required Tools:${NC}"
if [[ "$OSTYPE" == "darwin"* ]]; then
    check_command "xcodebuild" "Xcode"
    check_command "pkgbuild" "macOS packaging tools"
    check_command "hdiutil" "macOS disk utility"
fi
check_command "cmake" "CMake"
check_command "git" "Git"
echo ""

echo -e "${BLUE}Checking Source Files:${NC}"
check_file "$SCRIPT_DIR/Source/PluginProcessor.h" "PluginProcessor.h"
check_file "$SCRIPT_DIR/Source/PluginProcessor.cpp" "PluginProcessor.cpp"
check_file "$SCRIPT_DIR/Source/PluginEditor.h" "PluginEditor.h"
check_file "$SCRIPT_DIR/Source/PluginEditor.cpp" "PluginEditor.cpp"
check_file "$SCRIPT_DIR/Source/Synth.h" "Synth.h"
check_file "$SCRIPT_DIR/Source/Synth.cpp" "Synth.cpp"
echo ""

echo -e "${BLUE}Checking Plugin Headers:${NC}"
check_file "$SCRIPT_DIR/Source/Oscillator.h" "Oscillator.h"
check_file "$SCRIPT_DIR/Source/Filter.h" "Filter.h"
check_file "$SCRIPT_DIR/Source/Envelope.h" "Envelope.h"
check_file "$SCRIPT_DIR/Source/Voice.h" "Voice.h"
check_file "$SCRIPT_DIR/Source/Utils.h" "Utils.h"
echo ""

echo -e "${BLUE}Checking Build Outputs (if any):${NC}"
if [ -d "$SCRIPT_DIR/build/Release" ]; then
    echo -e "${GREEN}✓${NC} Release build directory found"

    if [ -d "$SCRIPT_DIR/build/Release/JX11.vst3" ]; then
        echo -e "${GREEN}  ✓${NC} VST3 plugin built"
    else
        echo -e "${YELLOW}  !${NC} VST3 plugin not found (not yet built)"
    fi

    if [ -d "$SCRIPT_DIR/build/Release/JX11.component" ]; then
        echo -e "${GREEN}  ✓${NC} AU plugin built"
    else
        echo -e "${YELLOW}  !${NC} AU plugin not found (not yet built)"
    fi

    if [ -d "$SCRIPT_DIR/build/Release/JX11.app" ]; then
        echo -e "${GREEN}  ✓${NC} Standalone app built"
    else
        echo -e "${YELLOW}  !${NC} Standalone app not found (not yet built)"
    fi
else
    echo -e "${YELLOW}!${NC} No build output found (builds not yet created)"
fi
echo ""

if [ -d "$SCRIPT_DIR/installers" ]; then
    echo -e "${GREEN}✓${NC} Installers directory exists"
    count=$(find "$SCRIPT_DIR/installers" -type f \( -name "*.dmg" -o -name "*.pkg" \) 2>/dev/null | wc -l)
    if [ "$count" -gt 0 ]; then
        echo -e "${GREEN}  ✓${NC} Found $count installer(s)"
        find "$SCRIPT_DIR/installers" -type f \( -name "*.dmg" -o -name "*.pkg" \) -exec ls -lh {} \; | awk '{print "    - " $9 " (" $5 ")"}'
    else
        echo -e "${YELLOW}  !${NC} No installers found (not yet created)"
    fi
else
    echo -e "${YELLOW}!${NC} Installers directory not found (not yet created)"
fi
echo ""

# Summary
echo -e "${BLUE}=== Validation Summary ===${NC}"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo -e "Ready to build. Run: ${GREEN}bash build_macos.sh${NC}"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}✓ Ready to build (with $WARNINGS warnings)${NC}"
    echo "Some optional tools are missing, but builds should work."
else
    echo -e "${RED}✗ $ERRORS error(s) found${NC}"
    echo "Please fix the issues above before building."
    exit 1
fi
