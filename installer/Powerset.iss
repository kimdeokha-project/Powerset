[Setup]
AppId=Powerset.Installer
AppName=Powerset
AppVersion={#PowersetVersion}
DefaultDirName={localappdata}\Powerset\Installer
PrivilegesRequired=lowest
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableFinishedPage=yes
Uninstallable=no
OutputBaseFilename=Powerset-Setup

[Files]
Source: "..\Powerset.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\install.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\scripts\*"; DestDir: "{app}\scripts"; Flags: ignoreversion recursesubdirs
Source: "..\config\*"; DestDir: "{app}\config"; Flags: ignoreversion recursesubdirs
Source: "..\modules\*"; DestDir: "{app}\modules"; Flags: ignoreversion recursesubdirs

[Run]
Filename: "{app}\Powerset.bat"; WorkingDir: "{app}"; Flags: nowait
