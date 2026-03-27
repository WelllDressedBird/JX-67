#!/bin/bash

# JX11 Windows Cross-Compilation Script (macOS to Windows)
# Builds Windows VST3 and Standalone using MinGW-w64

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_NAME="JX11"
BUILD_DIR="$SCRIPT_DIR/build_windows"
JUCE_PATH="${JUCE_PATH:-~/JUCE}"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}=== JX11 Windows Cross-Compilation Setup ===${NC}"

# Check if MinGW-w64 is installed
if ! command -v i686-w64-mingw32-gcc &> /dev/null; then
    echo -e "${YELLOW}MinGW-w64 not found. Installing via Homebrew...${NC}"

    if ! command -v brew &> /dev/null; then
        echo -e "${RED}Error: Homebrew not installed. Please install Homebrew first:${NC}"
        echo "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
        exit 1
    fi

    brew install mingw-w64
fi

# Check if CMake is installed
if ! command -v cmake &> /dev/null; then
    echo -e "${YELLOW}CMake not found. Installing via Homebrew...${NC}"
    brew install cmake
fi

# Expand JUCE path
JUCE_PATH="${JUCE_PATH/#\~/$HOME}"

if [ ! -d "$JUCE_PATH" ]; then
    echo -e "${RED}Error: JUCE not found at $JUCE_PATH${NC}"
    echo -e "${YELLOW}Please set JUCE_PATH environment variable:${NC}"
    echo "  export JUCE_PATH=/path/to/JUCE"
    exit 1
fi

echo -e "${GREEN}Found JUCE at: $JUCE_PATH${NC}"

# Create build directory
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Create MinGW-w64 toolchain file
cat > mingw_toolchain.cmake << 'CMAKE_EOF'
# MinGW-w64 toolchain for cross-compilation from macOS to Windows

set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR i686)

# Specify the cross compiler
set(CMAKE_C_COMPILER i686-w64-mingw32-gcc)
set(CMAKE_CXX_COMPILER i686-w64-mingw32-g++)
set(CMAKE_RC_COMPILER i686-w64-mingw32-windres)

# Specify the root path for the target environment
set(CMAKE_FIND_ROOT_PATH /usr/local/i686-w64-mingw32)

# Adjust the default behavior of the FIND_XXX() commands
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

# Additional flags
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -static-libgcc -static-libstdc++")
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} -static-libgcc -static-libstdc++")
CMAKE_EOF

echo -e "${BLUE}Running CMake configuration...${NC}"

# Configure with CMake
cmake .. \
    -DCMAKE_TOOLCHAIN_FILE="./mingw_toolchain.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DJUCE_PATH="$JUCE_PATH" \
    -DCMAKE_CXX_STANDARD=17

echo -e "${BLUE}Building Windows binaries...${NC}"
cmake --build . --config Release --parallel $(sysctl -n hw.logicalcpu)

echo -e "${GREEN}=== Build Complete ===${NC}"
echo -e "${GREEN}Windows binaries built to: $BUILD_DIR${NC}"

# Note for user
echo -e ""
echo -e "${YELLOW}Note: Cross-compilation support is experimental.${NC}"
echo -e "${YELLOW}For production Windows builds, consider using:${NC}"
echo -e "  - Windows machine with Visual Studio 2022"
echo -e "  - GitHub Actions with Windows runners"
echo -e "  - Virtual Machine running Windows"
