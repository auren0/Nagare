; Inno Setup 6. Build the app first:
;   flutter build windows --release
;   ISCC.exe installer.iss        -> build\installer\Nagare-Setup.exe
#define SourceDir "build\windows\x64\runner\Release"
; The same as in pubspec.yaml (checked by a test).
#define AppVersion "1.0.0"
; Must match the names in windows_notifications.dart and runner\main.cpp.
#define Aumid "app.nagare.downloader"
#define ToastGuid "3f0c8a4e-7d51-4b8a-9c2e-6a1f5d0b7e93"

[Setup]
AppId={{9B6E2C41-5A0D-4F5B-9E57-2D8C1A7F4B36}
AppName=Nagare
AppVersion={#AppVersion}
VersionInfoVersion={#AppVersion}
AppPublisher=Nagare
; Per user, no administrator rights.
PrivilegesRequired=lowest
DefaultDirName={autopf}\Nagare
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
AppMutex={#Aumid}
LicenseFile=LICENSE
SetupIconFile=windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\Nagare.exe
OutputDir=build\installer
OutputBaseFilename=Nagare-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Nagare"; Filename: "{app}\Nagare.exe"; AppUserModelID: "{#Aumid}"
Name: "{autodesktop}\Nagare"; Filename: "{app}\Nagare.exe"; AppUserModelID: "{#Aumid}"; Tasks: desktopicon

[Registry]
; Written by the app for its notifications; only removed here.
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\{#Aumid}"; Flags: dontcreatekey uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\CLSID\{{{#ToastGuid}}"; Flags: dontcreatekey uninsdeletekey
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\PushNotifications\Backup\{#Aumid}"; Flags: dontcreatekey uninsdeletekey

[Run]
Filename: "{app}\Nagare.exe"; Description: "{cm:LaunchProgram,Nagare}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Downloaded tools, partial files, caches and cookies. The library and settings
; (in %APPDATA%) and the downloaded videos stay.
Type: filesandordirs; Name: "{localappdata}\app.nagare\Nagare"
Type: dirifempty; Name: "{localappdata}\app.nagare"
