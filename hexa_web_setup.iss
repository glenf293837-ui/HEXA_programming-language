
[Setup]
AppName=Hexa 2.1
AppVersion=2.1
DefaultDirName={autopf}\Hexa
OutputBaseFilename=Hexa_Setup
PrivilegesRequired=admin
ChangesEnvironment=yes
[Registry]
Root: HKCR; Subkey: ".hexa"; ValueType: string; ValueData: "HexaFile"; Flags: uninsdeletevalue
Root: HKCR; Subkey: "HexaFile\shell\open\command"; ValueType: string; ValueData: "cmd.exe /k python ""{app}\hexa.py"" ""%1"""; Flags: uninsdeletekey
[Code]
var
DownloadPage: TDownloadWizardPage;
function OnProgress(const Url, FileName: String; const Progress, ProgressMax: Int64): Boolean;
begin
Result := True;
end;
procedure InitializeWizard;
begin
DownloadPage := CreateDownloadPage('Загрузка', 'Скачивание Hexa...', @OnProgress);
end;
function NextButtonClick(CurPageID: Integer): Boolean;
var
P, H, U, B: String;
begin
Result := True;
if CurPageID = wpReady then begin
P := 'https';
H := 'raw' + '.githubusercontent' + '.com';
U := '/glenf293837-ui/HEXA_programming-language/main/';
B := P + '://' + H + U;
DownloadPage.Clear;
DownloadPage.Add(B + 'hexa-lang.zip', 'hexa-lang.zip', '');
DownloadPage.Add(B + 'hexa-stdlib.zip', 'hexa-stdlib.zip', '');
DownloadPage.Show;
try
DownloadPage.Download;
except
MsgBox('Ошибка загрузки с GitHub!', mbError, MB_OK);
Result := False;
end;
DownloadPage.Hide;
end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
Z1, Z2, D, Cmd: String;
Res: Integer;
begin
if CurStep = ssPostInstall then begin
D := ExpandConstant('{app}');
ForceDirectories(D);
Z1 := ExpandConstant('{tmp}\hexa-lang.zip');
Z2 := ExpandConstant('{tmp}\hexa-stdlib.zip');
Cmd := '-NoProfile -Command "Expand-Archive -Path ''' + Z1 + ''' -DestinationPath ''' + D + ''' -Force; Expand-Archive -Path ''' + Z2 + ''' -DestinationPath ''' + D + '\lib'' -Force"';
Exec('powershell.exe', Cmd, '', SW_HIDE, ewWaitUntilTerminated, Res);
end;
end;
