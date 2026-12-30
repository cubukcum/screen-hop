; Inno Setup script for screen-hop (Windows).
;
; Admin-free by design: installs per-user to %LOCALAPPDATA%\Programs\screen-hop and registers
; autostart via the per-user HKCU\...\Run key (no UAC, no Scheduled Task elevation). Build with:
;   cargo build --release -p screenhop-ui
;   "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\screen-hop.iss
; Output: installer\dist\screen-hop-setup.exe
;
; Code-signing: this ships UNSIGNED for now; publish the SHA-256 (CI does this) so users can verify.
; A signing pass (Azure Trusted Signing or an OV/EV cert) is a documented follow-up — see
; installer\README.md.

#define AppName "screen-hop"
#define AppVersion "0.4.0"

[Setup]
AppId={{7F3A9C2E-1B4D-4E8A-9C5F-2D6E8A1B3C4D}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=screen-hop contributors
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
; Per-user install — no administrator rights required.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
DisableProgramGroupPage=yes
OutputDir=dist
OutputBaseFilename=screen-hop-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
VersionInfoVersion={#AppVersion}
WizardStyle=modern
SetupIconFile=..\crates\screenhop-ui\assets\screen-hop.ico
UninstallDisplayIcon={app}\screenhop-ui.exe

[Files]
Source: "..\target\release\screenhop-ui.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\vendor\mccs-db\COPYING"; DestDir: "{app}\licenses"; DestName: "mccs-db.txt"; Flags: ignoreversion

[Icons]
Name: "{group}\screen-hop"; Filename: "{app}\screenhop-ui.exe"
Name: "{group}\Uninstall screen-hop"; Filename: "{uninstallexe}"

[Tasks]
Name: "autostart"; Description: "Start screen-hop automatically when I sign in"; GroupDescription: "Startup:"

[Registry]
; An upgrade must also honor unchecking the previously enabled startup task.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: none; \
    ValueName: "screen-hop"; Flags: deletevalue; Tasks: not autostart
; Per-user autostart (no admin). Removed automatically on uninstall.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; \
    ValueName: "screen-hop"; ValueData: """{app}\screenhop-ui.exe"""; \
    Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\screenhop-ui.exe"; \
    Description: "Launch screen-hop now"; Flags: nowait postinstall skipifsilent

; Note: the selected monitor and two locally captured source values live in the app's config dir.
; They are intentionally NOT removed on uninstall, so a reinstall keeps local setup.
