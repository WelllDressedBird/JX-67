; JX11 Windows Installer (NSIS)
; This script creates a Windows installer for the JX11 plugin

!include "MUI2.nsh"
!include "x64.nsh"

; Product information
!define PRODUCT_NAME "JX11"
!define PRODUCT_VERSION "1.0.0"
!define PRODUCT_PUBLISHER "The Audio Programmer"
!define PRODUCT_WEB_SITE "https://www.theaudioprogrammer.com"
!define PRODUCT_DIR_REGKEY "Software\Microsoft\Windows\CurrentVersion\App Paths\${PRODUCT_NAME}.exe"
!define PRODUCT_UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT_NAME}"

; Set compression
SetCompressor /SOLID lzma
SetDatablockOptimize on

; Pages
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

; Language
!insertmacro MUI_LANGUAGE "English"

; MUI Settings
!define MUI_ABORTWARNING
!define MUI_ICON "installer.ico"
!define MUI_UNICON "installer.ico"

; Installer attributes
Name "${PRODUCT_NAME} ${PRODUCT_VERSION}"
OutFile "${PRODUCT_NAME}_${PRODUCT_VERSION}_Windows.exe"
InstallDir "$PROGRAMFILES\${PRODUCT_NAME}"
ShowInstDetails show
ShowUnInstDetails show

; Determine if 64-bit system
Function .onInit
    ${If} ${RunningX64}
        SetRegView 64
    ${EndIf}
FunctionEnd

; Installer sections
Section "Install"
    SetOutPath "$INSTDIR"
    SetOverwrite on

    ; Create plugin directories if they don't exist
    CreateDirectory "$APPDATA\VST3"
    CreateDirectory "$APPDATA\VST"

    ; VST3 Plugin (if it exists)
    ${If} ${FileExists} "build_windows\$PROGRAM_FILES64\${PRODUCT_NAME}.vst3\*.*"
        SetOutPath "$APPDATA\VST3"
        File /r "build_windows\$PROGRAM_FILES64\${PRODUCT_NAME}.vst3\*.*"
        SetOutPath "$INSTDIR"
        CreateDirectory "$APPDATA\VST3\${PRODUCT_NAME}.vst3"
    ${EndIf}

    ; Standalone application
    ${If} ${FileExists} "build_windows\$PROGRAM_FILES64\${PRODUCT_NAME}.exe"
        SetOutPath "$INSTDIR"
        File "build_windows\$PROGRAM_FILES64\${PRODUCT_NAME}.exe"

        ; Create shortcuts
        CreateDirectory "$SMPROGRAMS\${PRODUCT_NAME}"
        CreateShortcut "$SMPROGRAMS\${PRODUCT_NAME}\${PRODUCT_NAME}.lnk" "$INSTDIR\${PRODUCT_NAME}.exe"
        CreateShortcut "$SMPROGRAMS\${PRODUCT_NAME}\Uninstall.lnk" "$INSTDIR\uninstall.exe"
        CreateShortCut "$DESKTOP\${PRODUCT_NAME}.lnk" "$INSTDIR\${PRODUCT_NAME}.exe"
    ${EndIf}

    ; Write installation information
    WriteRegStr HKCU "${PRODUCT_UNINST_KEY}" "DisplayName" "${PRODUCT_NAME} ${PRODUCT_VERSION}"
    WriteRegStr HKCU "${PRODUCT_UNINST_KEY}" "UninstallString" "$INSTDIR\uninstall.exe"
    WriteRegStr HKCU "${PRODUCT_UNINST_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
    WriteRegStr HKCU "${PRODUCT_UNINST_KEY}" "URLInfoAbout" "${PRODUCT_WEB_SITE}"
    WriteRegStr HKCU "${PRODUCT_UNINST_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"

    ; Create uninstaller
    WriteUninstaller "$INSTDIR\uninstall.exe"
SectionEnd

; Uninstaller section
Section "Uninstall"
    ; Remove plugin files
    RMDir /r "$APPDATA\VST3\${PRODUCT_NAME}.vst3"
    RMDir /r "$APPDATA\VST\${PRODUCT_NAME}"

    ; Remove standalone application
    RMDir /r "$INSTDIR"

    ; Remove shortcuts
    RMDir /r "$SMPROGRAMS\${PRODUCT_NAME}"
    Delete "$DESKTOP\${PRODUCT_NAME}.lnk"

    ; Remove registry entries
    DeleteRegKey HKCU "${PRODUCT_UNINST_KEY}"
SectionEnd
