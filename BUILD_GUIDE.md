# JX11 Plugin Build & Installer Guide

This guide explains how to build installers for the JX11 synthesizer plugin on Windows and macOS.

## Table of Contents
1. [macOS Build](#macos-build)
2. [Windows Build (Cross-Compilation)](#windows-build-cross-compilation)
3. [Windows Build (Native)](#windows-build-native)
4. [Automated CI/CD](#automated-cicd)

---

## macOS Build

### Prerequisites
- macOS 10.13+
- Xcode 12+ (installed via App Store or Command Line Tools)
- JUCE framework
- ~2GB disk space for builds

### Quick Start

1. **Build all plugin formats:**
   ```bash
   bash build_macos.sh
   ```
   This builds:
   - VST3 plugin
   - AU plugin
   - Standalone application

2. **Create installers:**
   ```bash
   bash create_macos_installer.sh
   ```
   This creates:
   - Individual .dmg files for each format
   - Individual .pkg files for each format
   - A combined .dmg with all formats

3. **Find your installers:**
   ```bash
   ls -lh installers/
   ```
   Installers are in the `installers/` directory with names like:
   - `JX11_VST3_1.0.0.dmg`
   - `JX11_AU_1.0.0.pkg`
   - `JX11_Standalone_1.0.0.dmg`
   - `JX11_Complete_1.0.0.dmg`

### Manual Build (Advanced)

If you prefer to build in Xcode:

1. Open the project:
   ```bash
   open Builds/MacOSX/JX11.xcodeproj
   ```

2. Select target and build:
   - Product → Scheme → Choose format (VST3, AU, or Standalone)
   - Product → Build

3. Find binaries in:
   ```
   Builds/MacOSX/build/Release/
   ```

### Installation Instructions

Users can install via:

**DMG Method (drag & drop):**
1. Open the .dmg file
2. Drag plugin/app to the appropriate folder
3. Restart DAW

**PKG Method (automatic):**
1. Double-click the .pkg file
2. Follow the installer wizard
3. Plugin installs automatically to correct location

**Plugin Locations:**
- VST3: `/Library/Audio/Plug-Ins/VST3/`
- AU: `/Library/Audio/Plug-Ins/Components/`
- Standalone: `/Applications/`

---

## Windows Build (Cross-Compilation)

### Prerequisites
- macOS (obviously)
- MinGW-w64 (installed automatically if missing)
- CMake 3.21+
- JUCE framework
- ~3GB disk space

### Quick Start

1. **Set JUCE path:**
   ```bash
   export JUCE_PATH=~/JUCE
   ```
   (Adjust path to your JUCE installation)

2. **Build Windows binaries:**
   ```bash
   bash build_windows_cross.sh
   ```

3. **Check the output:**
   ```bash
   ls -lh build_windows/
   ```

### Important Notes

⚠️ **Cross-compilation is experimental** and may not work perfectly for all scenarios. Consider these alternatives:

1. **Recommended: Use GitHub Actions** (see [Automated CI/CD](#automated-cicd))
   - Free Windows runners
   - No local setup needed
   - Automated builds on every commit

2. **Alternative: Windows VM or Machine**
   - Most reliable for production builds
   - Use Visual Studio 2022 or Build Tools
   - See [Windows Build (Native)](#windows-build-native)

3. **Alternative: Cloud Build Services**
   - AppVeyor, Azure Pipelines
   - Dedicated Windows build infrastructure

---

## Windows Build (Native)

### Prerequisites (on Windows)
- Windows 10 or 11
- Visual Studio 2022 (Community edition is free)
- JUCE framework
- ~5GB disk space

### Build Steps

1. **Use JUCE Projucer to export projects:**
   ```
   Open JX11.jucer with JUCE Projucer
   File → Save and Open in IDE → Visual Studio 2022
   ```

2. **Build in Visual Studio:**
   - Open `Builds/VisualStudio2022/JX11.sln`
   - Select "Release" configuration
   - Build → Build Solution

3. **Create installer:**
   - Install NSIS: https://nsis.sourceforge.io/
   - Use provided `JX11_Installer.nsi` file
   - Compile with: `makensis JX11_Installer.nsi`

4. **Installer output:**
   - `JX11_1.0.0_Windows.exe` in project root

### Installation Instructions (for users)

1. Download `JX11_1.0.0_Windows.exe`
2. Run the installer
3. Follow the wizard
4. Restart your DAW
5. Plugin appears in your DAW's plugin list

---

## Automated CI/CD

### GitHub Actions (Recommended)

Create `.github/workflows/build.yml`:

```yaml
name: Build JX11

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]
  release:
    types: [created]

jobs:
  build-macos:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build macOS
        run: bash "Chapter Code/Chapter 12/build_macos.sh"
      - name: Create installers
        run: bash "Chapter Code/Chapter 12/create_macos_installer.sh"
      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: macos-installers
          path: "Chapter Code/Chapter 12/installers/*.dmg"

  build-windows:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup build environment
        run: |
          choco install cmake
      - name: Build Windows
        run: |
          cd "Chapter Code/Chapter 12"
          cmake -G "Visual Studio 17 2022" -B build_windows
          cmake --build build_windows --config Release
      - name: Create installer
        run: |
          choco install nsis
          cd "Chapter Code/Chapter 12"
          makensis JX11_Installer.nsi
      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: windows-installers
          path: "Chapter Code/Chapter 12/*.exe"
```

**To use:**
1. Commit this file to `.github/workflows/build.yml`
2. Push to GitHub
3. Builds run automatically
4. Download artifacts from Actions tab

---

## Troubleshooting

### macOS Issues

**"xcodebuild not found"**
- Install Xcode: `xcode-select --install`

**"VST3 plugin not found"**
- Check that JUCE is properly installed
- Verify module paths in JX11.jucer

**Build fails with "JUCE modules not found"**
- Update module paths in JX11.jucer
- Open with Projucer and fix paths

### Windows Issues

**"MinGW-w64 not found"**
- The script attempts to install it via Homebrew
- Manual install: `brew install mingw-w64`

**CMake configuration fails**
- Verify JUCE_PATH is set correctly
- Try: `export JUCE_PATH=/absolute/path/to/JUCE`

**Installer script fails**
- Install NSIS: `choco install nsis` (Windows)
- Or download from: https://nsis.sourceforge.io/

---

## Version Management

To update the version:

1. **In JX11.jucer:**
   - Open with Projucer
   - Change "Project Version"
   - Save

2. **In CMakeLists.txt:**
   ```cmake
   project(JX11 VERSION 1.0.1 LANGUAGES CXX)
   ```

3. **In build scripts:**
   ```bash
   VERSION="1.0.1"
   ```

4. **In NSIS installer:**
   ```nsi
   !define PRODUCT_VERSION "1.0.1"
   ```

---

## Distribution

### macOS Distribution
- Upload .dmg files to releases
- Include both VST3 and AU versions
- Host on your website or GitHub Releases

### Windows Distribution
- Upload .exe installer to releases
- Consider code signing for Windows Defender SmartScreen trust
- Host on your website or GitHub Releases

### Code Signing (Recommended)

**macOS:**
- Requires Apple Developer account
- Notarization required for Gatekeeper
- Codesign binaries before distribution

**Windows:**
- Requires code signing certificate
- Use Microsoft Authenticode certificate
- Signtool command: `signtool sign /f cert.pfx binary.exe`

---

## Support

For issues or questions:
- Check existing GitHub issues
- Read JUCE documentation: https://docs.juce.com
- Visit The Audio Programmer: https://www.theaudioprogrammer.com
