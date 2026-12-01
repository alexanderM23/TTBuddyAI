; TTBuddyAI installer (Inno Setup 6). Build with ..\build.ps1
#define AppName "TTBuddyAI"
#define AppVersion "1.0"
#define AppExe "TTBuddyAI.exe"
#define AppPublisher "Alex Orren"

[Setup]
; Never change AppId: upgrades and uninstall are matched by it.
AppId={{7C0A3E52-9B7F-4F0E-A4C1-2E8D5B61C9A4}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
VersionInfoVersion=1.0.0.0
DefaultDirName={autopf}\{#AppName}
DisableProgramGroupPage=yes
DisableWelcomePage=no
DisableDirPage=no
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename={#AppName}-Setup-{#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#AppExe}
; A running AutoHotkey exe is closed by the code below, not by Restart Manager.
CloseApplications=no

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"; InfoBeforeFile: "info-en.txt"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"; InfoBeforeFile: "info-ru.txt"

[CustomMessages]
en.Autostart=Start TTBuddyAI together with Windows
ru.Autostart=Запускать TTBuddyAI вместе с Windows
en.AutostartGroup=Startup:
ru.AutostartGroup=Автозапуск:
en.Hotkeys=TTBuddyAI hotkeys
ru.Hotkeys=Горячие клавиши TTBuddyAI

[Tasks]
Name: "autostart"; Description: "{cm:Autostart}"; GroupDescription: "{cm:AutostartGroup}"; Flags: unchecked

[Files]
Source: "..\dist\{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\TTBuddyAI_v2.ahk"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion
; The exe contains the AutoHotkey interpreter (GPL v2).
Source: "..\AutoHotkey-LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "info-en.txt"; DestDir: "{app}"; DestName: "Hotkeys.txt"; Languages: en; Flags: ignoreversion
Source: "info-ru.txt"; DestDir: "{app}"; DestName: "Hotkeys.txt"; Languages: ru; Flags: ignoreversion

[InstallDelete]
; Re-created below only if the autostart box is checked.
Type: files; Name: "{userstartup}\{#AppName}.lnk"

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autoprograms}\{cm:Hotkeys}"; Filename: "{app}\Hotkeys.txt"
Name: "{userstartup}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: autostart

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/IM {#AppExe} /F"; Flags: runhidden; RunOnceId: "StopTTBuddyAI"

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  { Stop a running copy so that the exe can be replaced on upgrade. }
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM {#AppExe} /F', '', SW_HIDE,
       ewWaitUntilTerminated, ResultCode);
  Sleep(300);
  Result := '';
end;
