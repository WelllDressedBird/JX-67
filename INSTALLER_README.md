# JX11 Plugin Installer System

This directory contains automated build scripts and installer creation tools for the JX11 synthesizer plugin on Windows and macOS.

## Quick Start

### For macOS Users (Recommended)

1. **Build the plugins:**
   ```bash
   bash build_macos.sh
   ```

2. **Create installers:**
   ```bash
   bash create_macos_installer.sh
   ```

3. **Find your installers:**
   ```bash
   ls -lh installers/
   ```

**Done!** Your installers are ready in the `installers/` folder.

### For Windows Users

Two options:

#### Option A: Automated GitHub Actions (Easiest)
1. Push to GitHub with the included GitHub Actions workflow
2. Installers build automatically
3. Download from the Actions tab

#### Option B: Native Windows Build
1. Install Visual Studio 2022
2. Open `Builds/VisualStudio2022/JX11.sln`
3. Build in Release mode
4. See BUILD_GUIDE.md for installer creation

---

## What This System Provides

### Scripts

| Script | Purpose | Platform |
|--------|---------|----------|
| `build_macos.sh` | Build VST3, AU, and Standalone | macOS |
| `create_macos_installer.sh` | Create .dmg and .pkg files | macOS |
| `build_windows_cross.sh` | Cross-compile for Windows | macOS → Windows |
| `validate_build.sh` | Check build environment | Any |

### Configuration Files

| File | Purpose |
|------|---------|
| `CMakeLists.txt` | CMake build configuration (Windows/Linux support) |
| `JX11_Installer.nsi` | Windows NSIS installer script |
| `.github_workflows_build.yml` | GitHub Actions automation |
| `BUILD_GUIDE.md` | Comprehensive build documentation |

---

## File Descriptions

### build_macos.sh
Builds all plugin formats using Xcode. Automatically handles:
- VST3 plugin compilation
- AU plugin compilation
- Standalone application compilation
- Output organization in `build/Release/`

**Usage:**
```bash
bash build_macos.sh
```

**Output:** `build/Release/` containing:
- `JX11.vst3`
- `JX11.component`
- `JX11.app`

### create_macos_installer.sh
Creates professional macOS installers:
- Individual .dmg files (drag & drop installers)
- Individual .pkg files (automatic installers)
- Combined .dmg with all formats
- Installation instructions included

**Usage:**
```bash
bash create_macos_installer.sh
```

**Output:** `installers/` containing:
- `JX11_VST3_1.0.0.dmg`
- `JX11_VST3_1.0.0.pkg`
- `JX11_AU_1.0.0.dmg`
- `JX11_AU_1.0.0.pkg`
- `JX11_Standalone_1.0.0.dmg`
- `JX11_Standalone_1.0.0.pkg`
- `JX11_Complete_1.0.0.dmg` (all-in-one)

### build_windows_cross.sh
Sets up cross-compilation from macOS to Windows using MinGW-w64. **Note:** This is experimental and not recommended for production builds. Use GitHub Actions instead.

**Prerequisites:**
- MinGW-w64 (installed automatically via Homebrew if missing)
- CMake 3.21+
- JUCE framework

**Usage:**
```bash
export JUCE_PATH=~/JUCE
bash build_windows_cross.sh
```

### validate_build.sh
Checks that your environment is set up correctly:
- Project files present
- Build scripts present
- Required tools installed
- Source code ready

**Usage:**
```bash
bash validate_build.sh
```

### CMakeLists.txt
CMake configuration for cross-platform building. Supports:
- Windows native builds
- Linux builds
- Windows cross-compilation from macOS

Used by `build_windows_cross.sh` and GitHub Actions workflows.

### JX11_Installer.nsi
NSIS (Nullsoft Scriptable Install System) configuration for creating Windows installers.

**To build manually:**
1. Install NSIS: https://nsis.sourceforge.io/
2. Run: `makensis JX11_Installer.nsi`
3. Output: `JX11_1.0.0_Windows.exe`

### .github_workflows_build.yml
GitHub Actions workflow file. To use:

1. Create directory: `.github/workflows/`
2. Copy this file: `mv .github_workflows_build.yml .github/workflows/build.yml`
3. Commit and push to GitHub
4. Builds run automatically on every push and tag

**Features:**
- Builds both macOS and Windows installers
- Runs on every push to main/develop
- Creates releases on git tags
- Artifacts available for download

---

## Installer Formats Explained

### macOS

**VST3 (.vst3)**
- Modern plugin standard
- Works in: Logic Pro, Studio One, Cubase, Ableton Live, etc.
- Location: `/Library/Audio/Plug-Ins/VST3/`

**AU (.component)**
- Apple Audio Units (legacy but still supported)
- Works in: Logic Pro, Garageband, etc.
- Location: `/Library/Audio/Plug-Ins/Components/`

**Standalone (.app)**
- Run as a regular application
- No DAW required
- Location: `/Applications/`

### Windows

**VST3 (.vst3)**
- Modern plugin standard
- Works in: Studio One, Cubase, FL Studio, Reaper, etc.
- Location: `C:\Program Files\Common Files\VST3\`

**Standalone (.exe)**
- Run as a regular application
- No DAW required

---

## Version Management

To update the version (e.g., from 1.0.0 to 1.1.0):

1. **In build scripts:**
   ```bash
   VERSION="1.1.0"  # Update in build_macos.sh and create_macos_installer.sh
   ```

2. **In CMakeLists.txt:**
   ```cmake
   project(JX11 VERSION 1.1.0 LANGUAGES CXX)
   ```

3. **In JX11.jucer:**
   - Open with JUCE Projucer
   - Change "Project Version" to 1.1.0
   - Save

4. **In NSIS installer:**
   ```nsi
   !define PRODUCT_VERSION "1.1.0"
   ```

---

## Distribution Checklist

- [ ] Increment version number
- [ ] Update version in all files
- [ ] Run `validate_build.sh` to verify setup
- [ ] Build macOS installers: `bash build_macos.sh`
- [ ] Create macOS installers: `bash create_macos_installer.sh`
- [ ] Test installers on target systems
- [ ] Build Windows installers (GitHub Actions or native Windows)
- [ ] Code sign binaries (optional but recommended)
- [ ] Create GitHub release
- [ ] Upload .dmg, .pkg, and .exe files to release
- [ ] Update website/documentation with new download links
- [ ] Announce release

---

## Troubleshooting

### "command not found: xcodebuild"
```bash
xcode-select --install
```

### "JUCE modules not found"
Update paths in JX11.jucer with JUCE Projucer, or set environment:
```bash
export JUCE_PATH=/path/to/JUCE
```

### Build fails on macOS
Run validation first:
```bash
bash validate_build.sh
```

### Windows cross-compilation issues
**Recommended:** Use GitHub Actions instead
```bash
# GitHub Actions builds Windows automatically
git tag v1.0.0
git push origin v1.0.0
# Download from GitHub Actions artifacts tab
```

---

## Support

- **Build Guide:** See `BUILD_GUIDE.md` for detailed instructions
- **JUCE Documentation:** https://docs.juce.com
- **The Audio Programmer:** https://www.theaudioprogrammer.com

---

## License

These build scripts are provided as-is for the JX11 synthesizer plugin project.
