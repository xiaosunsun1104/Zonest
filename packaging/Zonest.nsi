Unicode true
RequestExecutionLevel user
CRCCheck force
SetCompressor /SOLID lzma

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "WinVer.nsh"
!include "x64.nsh"

!define UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zonest"

Name "桌辑 Zonest ${AppVersion}"
OutFile "${InstallerOutput}"
InstallDir "$LOCALAPPDATA\Programs\Zonest"
InstallDirRegKey HKCU "${UninstallKey}" "InstallLocation"
VIProductVersion "${WindowsVersion}"
VIAddVersionKey /LANG=1033 "ProductName" "Zonest"
VIAddVersionKey /LANG=1033 "FileDescription" "Zonest Windows Installer"
VIAddVersionKey /LANG=1033 "FileVersion" "${AppVersion}"
VIAddVersionKey /LANG=1033 "ProductVersion" "${AppVersion}"
VIAddVersionKey /LANG=1033 "LegalCopyright" "Zonest and SnowDesktop contributors"

!define MUI_ICON "${AppIcon}"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Zonest.exe"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "SimpChinese"

LangString InstallApp ${LANG_ENGLISH} "Zonest"
LangString InstallApp ${LANG_SIMPCHINESE} "桌辑"
LangString DesktopShortcut ${LANG_ENGLISH} "Create a desktop shortcut"
LangString DesktopShortcut ${LANG_SIMPCHINESE} "创建桌面快捷方式"
LangString UnsupportedWindows ${LANG_ENGLISH} "This installer requires Windows 11 x64."
LangString UnsupportedWindows ${LANG_SIMPCHINESE} "此安装包需要 Windows 11 x64。"
LangString AppInUse ${LANG_ENGLISH} "Close the installed copy of Zonest, then try again."
LangString AppInUse ${LANG_SIMPCHINESE} "请关闭已安装的桌辑后重试。"
LangString DifferentLocation ${LANG_ENGLISH} "Choose your existing Zonest installation folder for this update."
LangString DifferentLocation ${LANG_SIMPCHINESE} "请为此更新选择桌辑现有的安装目录。"

Function .onInit
  ${IfNot} ${AtLeastWin11}
  ${OrIfNot} ${IsNativeAMD64}
    MessageBox MB_OK|MB_ICONSTOP "$(UnsupportedWindows)" /SD IDOK
    SetErrorLevel 2
    Abort
  ${EndIf}
  SetShellVarContext current
  SetRegView 64
FunctionEnd

!macro RequireClosedApp
  IfFileExists "$INSTDIR\Zonest.exe" 0 appClosed
  ClearErrors
  FileOpen $0 "$INSTDIR\Zonest.exe" a
  IfErrors appLocked
  FileClose $0
  Goto appClosed
  appLocked:
    MessageBox MB_OK|MB_ICONSTOP "$(AppInUse)" /SD IDOK
    SetErrorLevel 2
    Abort
  appClosed:
!macroend

Section "$(InstallApp)"
  SectionIn RO
  ReadRegStr $0 HKCU "${UninstallKey}" "InstallLocation"
  ${If} $0 != ""
  ${AndIf} $0 != $INSTDIR
    MessageBox MB_OK|MB_ICONSTOP "$(DifferentLocation)" /SD IDOK
    SetErrorLevel 2
    Abort
  ${EndIf}
  !insertmacro RequireClosedApp
  SetOutPath "$INSTDIR"
  File /r "${PayloadDir}\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortCut "$SMPROGRAMS\Zonest.lnk" "$INSTDIR\Zonest.exe"

  WriteRegStr HKCU "${UninstallKey}" "DisplayName" "桌辑 (Zonest)"
  WriteRegStr HKCU "${UninstallKey}" "DisplayVersion" "${AppVersion}"
  WriteRegStr HKCU "${UninstallKey}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UninstallKey}" "DisplayIcon" "$INSTDIR\Zonest.exe"
  WriteRegStr HKCU "${UninstallKey}" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegStr HKCU "${UninstallKey}" "QuietUninstallString" '$\"$INSTDIR\Uninstall.exe$\" /S'
  WriteRegDWORD HKCU "${UninstallKey}" "NoModify" 1
  WriteRegDWORD HKCU "${UninstallKey}" "NoRepair" 1
SectionEnd

Section /o "$(DesktopShortcut)"
  SetOutPath "$INSTDIR"
  CreateShortCut "$DESKTOP\Zonest.lnk" "$INSTDIR\Zonest.exe"
  WriteRegDWORD HKCU "${UninstallKey}" "DesktopShortcut" 1
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  SetRegView 64
  !insertmacro RequireClosedApp
  Delete "$SMPROGRAMS\Zonest.lnk"
  ReadRegDWORD $0 HKCU "${UninstallKey}" "DesktopShortcut"
  ${If} $0 = 1
    Delete "$DESKTOP\Zonest.lnk"
  ${EndIf}
  DeleteRegKey HKCU "${UninstallKey}"
  !include "${UninstallList}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
