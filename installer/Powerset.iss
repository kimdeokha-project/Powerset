[Setup]
AppId=Powerset.Installer
AppName=Powerset
AppVersion={#PowersetVersion}
DefaultDirName={localappdata}\Powerset\Installer
PrivilegesRequired=lowest
DisableStartupPrompt=yes
DisableWelcomePage=yes
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
SetupLogging=yes
Uninstallable=no
OutputBaseFilename=Powerset-Setup

[Files]
Source: "check-update.ps1"; Flags: dontcopy
Source: "..\Powerset.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\install.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\scripts\*"; DestDir: "{app}\scripts"; Flags: ignoreversion recursesubdirs
Source: "..\config\*"; DestDir: "{app}\config"; Flags: ignoreversion recursesubdirs
Source: "..\modules\*"; DestDir: "{app}\modules"; Flags: ignoreversion recursesubdirs
Source: "..\dist\CascadiaCodeNF\*"; DestDir: "{app}\fonts\CascadiaCodeNF"; Flags: ignoreversion

[INI]
Filename: "{app}\release.ini"; Section: "Powerset"; Key: "Version"; String: "{#PowersetVersion}"

[Code]
const
  EM_SCROLLCARET = $00B7;

var
  ModePage: TInputOptionWizardPage;
  ProgressLog: TNewMemo;
  SetupRunning, SetupSucceeded: Boolean;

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

procedure InitializeWizard;
begin
  ModePage := CreateInputOptionPage(wpWelcome, 'Powerset setup',
    'Choose what you want to do.', '', True, False);
  ModePage.Add('Install Powerset');
  ModePage.Add('Update an existing installation');
  ModePage.SelectedValueIndex := 0;

  ProgressLog := TNewMemo.Create(WizardForm);
  ProgressLog.Parent := WizardForm.InstallingPage;
  ProgressLog.ReadOnly := True;
  ProgressLog.ScrollBars := ssVertical;
  ProgressLog.SetBounds(WizardForm.ProgressGauge.Left,
    WizardForm.ProgressGauge.Top + WizardForm.ProgressGauge.Height + ScaleY(12),
    WizardForm.ProgressGauge.Width, ScaleY(132));
  ProgressLog.Visible := False;
end;

procedure AppendSetupOutput(const S: String; const Error, FirstLine: Boolean);
begin
  Log(S);
  ProgressLog.Lines.Add(S);
  ProgressLog.SelStart := Length(ProgressLog.Text);
  SendMessage(ProgressLog.Handle, EM_SCROLLCARET, 0, 0);
  if (Trim(S) <> '') and (not Error) then
    WizardForm.StatusLabel.Caption := S;
end;

function GetCustomSetupExitCode: Integer;
begin
  if SetupSucceeded then
    Result := 0
  else
    Result := 1;
end;

procedure CancelButtonClick(CurPageID: Integer; var Cancel, Confirm: Boolean);
begin
  if SetupRunning then
  begin
    Cancel := False;
    Confirm := False;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Argument: String;
  ResultCode: Integer;
begin
  if CurStep <> ssPostInstall then
    Exit;
  if ModePage.SelectedValueIndex = 1 then
    Argument := '--installer-update'
  else
    Argument := '--installer-install';

  WizardForm.FilenameLabel.Visible := False;
  WizardForm.StatusLabel.Caption := 'Starting Powerset setup...';
  WizardForm.ProgressGauge.Style := npbstMarquee;
  ProgressLog.Visible := True;
  SetupRunning := True;
  try
    try
      if ExecAndLogOutput(ExpandConstant('{app}\Powerset.bat'), Argument,
        ExpandConstant('{app}'), SW_SHOWNORMAL, ewWaitUntilTerminated,
        ResultCode, @AppendSetupOutput) then
        SetupSucceeded := ResultCode = 0
      else
        AppendSetupOutput(SysErrorMessage(ResultCode), True, False);
    except
      AppendSetupOutput(GetExceptionMessage, True, False);
    end;
  finally
    SetupRunning := False;
    WizardForm.ProgressGauge.Style := npbstNormal;
  end;
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID <> wpFinished then
    Exit;
  if SetupSucceeded then
    WizardForm.FinishedLabel.Caption :=
      'Powerset is ready. Reopen Windows Terminal and run nvim when you want to set up LazyVim.'
  else
  begin
    WizardForm.FinishedHeadingLabel.Caption := 'Powerset setup is incomplete';
    WizardForm.FinishedLabel.Caption := 'Review the output below. You can select and copy the text.';
  end;
  ProgressLog.Parent := WizardForm.FinishedPage;
  ProgressLog.SetBounds(WizardForm.FinishedLabel.Left,
    WizardForm.FinishedLabel.Top + ScaleY(48),
    WizardForm.FinishedLabel.Width, ScaleY(110));
end;
