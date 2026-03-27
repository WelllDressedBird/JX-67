# JX11 Installer - Quick Start

## macOS: Build in 2 Commands

```bash
# 1. Build plugins
bash build_macos.sh

# 2. Create installers
bash create_macos_installer.sh

# 3. Find installers
ls -lh installers/
```

**Done!** Your `.dmg` and `.pkg` files are ready.

---

## Windows: Use GitHub Actions (Recommended)

1. **Copy the workflow file:**
   ```bash
   mkdir -p .github/workflows
   cp .github_workflows_build.yml .github/workflows/build.yml
   ```

2. **Commit and push:**
   ```bash
   git add .github/workflows/build.yml
   git commit -m "Add automated build workflow"
   git push
   ```

3. **Download installers:**
   - Go to GitHub → Actions tab
   - Click latest workflow run
   - Download artifacts under "windows-installers"

---

## Windows: Build Locally (Advanced)

**On a Windows machine with Visual Studio 2022:**

```bash
# 1. Build
mkdir build_windows
cd build_windows
cmake .. -G "Visual Studio 17 2022" -A x64
cmake --build . --config Release

# 2. Install NSIS and create installer
choco install nsis
cd ..
makensis JX11_Installer.nsi
```

Output: `JX11_1.0.0_Windows.exe`

---

## Installation for Users

### macOS
- **Option 1:** Drag & drop from .dmg file
- **Option 2:** Double-click .pkg for automatic installation

### Windows
- Double-click `JX11_1.0.0_Windows.exe` and follow wizard

---

## Plugin Locations After Installation

**macOS:**
- VST3: `/Library/Audio/Plug-Ins/VST3/JX11.vst3`
- AU: `/Library/Audio/Plug-Ins/Components/JX11.component`
- Standalone: `/Applications/JX11.app`

**Windows:**
- VST3: `C:\Program Files\Common Files\VST3\JX11.vst3`
- Standalone: Start menu → JX11

---

## Check Your Setup

```bash
bash validate_build.sh
```

This verifies all tools and files are ready to go.

---

## Full Documentation

For detailed instructions, see [BUILD_GUIDE.md](BUILD_GUIDE.md) and [INSTALLER_README.md](INSTALLER_README.md).
