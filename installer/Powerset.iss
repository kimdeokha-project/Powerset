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
Source: "check-update.ps1"; Flags: dontcopy
Source: "..\Powerset.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\install.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\scripts\*"; DestDir: "{app}\scripts"; Flags: ignoreversion recursesubdirs
Source: "..\config\*"; DestDir: "{app}\config"; Flags: ignoreversion recursesubdirs
Source: "..\modules\*"; DestDir: "{app}\modules"; Flags: ignoreversion recursesubdirs

[INI]
Filename: "{app}\release.ini"; Section: "Powerset"; Key: "Version"; String: "{#PowersetVersion}"

[Run]
Filename: "{app}\Powerset.bat"; WorkingDir: "{app}"; Flags: nowait

[Code]
function InitializeSetup: Boolean;
var
  ResultCode: Integer;
begin
  Result := True;
  if not FileExists(ExpandConstant('{localappdata}\Powerset\installed-version.txt')) then
    Exit;
  ExtractTemporaryFile('check-update.ps1');
  if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -ExecutionPolicy Bypass -File "' +
    ExpandConstant('{tmp}\check-update.ps1') + '" -BundledVersion {#PowersetVersion}',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode) or
    ((ResultCode <> 0) and (ResultCode <> 10)) then
  begin
    MsgBox('Powerset could not run the update check.', mbError, MB_OK);
    Result := False;
    Exit;
  end;
  Result := ResultCode = 0;
end;
