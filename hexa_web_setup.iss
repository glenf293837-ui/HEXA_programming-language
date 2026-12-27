[Setup]
AppName=Hexa 2.1 (Unversing Root)
AppVersion=2.1
DefaultDirName={autopf}\Hexa
DefaultGroupName=Hexa 2.1
OutputDir=Output
OutputBaseFilename=Hexa_2.1_WebInstaller
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=admin
ChangesEnvironment=yes

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "addtopath"; Description: "Добавить Hexa в PATH (запуск из любой папки)"; GroupDescription: "Настройки:"
Name: "assoc"; Description: "Открывать файлы .hexa двойным кликом"; GroupDescription: "Настройки:"

[Icons]
Name: "{group}\Hexa REPL"; Filename: "cmd.exe"; Parameters: "/k python ""{app}\hexa.py"""; WorkingDir: "{app}"
Name: "{group}\Удалить Hexa 2.1"; Filename: "{uninstallexe}"

[Registry]
Root: HKCR; Subkey: ".hexa"; ValueType: string; ValueName: ""; ValueData: "UnversingRoot.HexaFile"; Flags: uninsdeletevalue; Tasks: assoc
Root: HKCR; Subkey: "UnversingRoot.HexaFile"; ValueType: string; ValueName: ""; ValueData: "Hexa 2.1 Source File"; Flags: uninsdeletekey; Tasks: assoc
Root: HKCR; Subkey: "UnversingRoot.HexaFile\shell\open\command"; ValueType: string; ValueName: ""; ValueData: "cmd.exe /k python """"{app}\hexa.py"""" """"%1"""""; Tasks: assoc

[Code]
var
  DownloadPage: TDownloadWizardPage;

function OnDownloadProgress(const Url, FileName: String; const Progress, ProgressMax: Int64): Boolean;
begin
  Result := True;
end;

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(SetupMessage(msgWizardPreparing), SetupMessage(msgPreparingDesc), @OnDownloadProgress);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpReady then begin
    DownloadPage.Clear;
    DownloadPage.Add('https://githubusercontent.com', 'hexa-lang.zip', '');
    DownloadPage.Add('https://githubusercontent.com', 'hexa-stdlib.zip', '');
    DownloadPage.Show;
    try
      try
        DownloadPage.Download;
      except
        if DownloadPage.AbortedByUser then
          Log('Отменено пользователем.')
        else
          SuppressibleMsgBox('Ошибка загрузки архивов с GitHub. Проверьте подключение к интернету.', mbCriticalError, MB_OK, IDOK);
        Result := False;
      end;
    finally
      DownloadPage.Hide;
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  LangZip, StdlibZip, AppDir, PsCmd, Path: String;
  ResultCode: Integer;
begin
  if CurStep = ssPostInstall then begin
    AppDir := ExpandConstant('{app}');
    ForceDirectories(AppDir);
    LangZip := ExpandConstant('{tmp}\hexa-lang.zip');
    StdlibZip := ExpandConstant('{tmp}\hexa-stdlib.zip');

    // Распаковка обоих архивов в папку установки (даже если внутри есть вложенная папка)
    PsCmd := '-NoProfile -Command "' +
      'Expand-Archive -Path ''' + LangZip + ''' -DestinationPath ''' + ExpandConstant('{tmp}\lang') + ''' -Force; ' +
      'Get-ChildItem -Path ''' + ExpandConstant('{tmp}\lang') + ''' -Recurse -File | ForEach-Object { Copy-Item $_.FullName -Destination ''' + AppDir + ''' -Force }; ' +
      'New-Item -ItemType Directory -Force -Path ''' + AppDir + '\lib'' | Out-Null; ' +
      'Expand-Archive -Path ''' + StdlibZip + ''' -DestinationPath ''' + ExpandConstant('{tmp}\stdlib') + ''' -Force; ' +
      'Get-ChildItem -Path ''' + ExpandConstant('{tmp}\stdlib') + ''' -Filter ''*.hexa'' -Recurse | ForEach-Object { Copy-Item $_.FullName -Destination ''' + AppDir + '\lib'' -Force }' +
      '"';

    Exec('powershell.exe', PsCmd, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

    // Добавление в PATH
    if WizardIsTaskSelected('addtopath') then begin
      if RegQueryStringValue(HKEY_LOCAL_MACHINE, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Path) then begin
        if Pos(AppDir, Path) = 0 then begin
          Path := Path + ';' + AppDir;
          RegWriteStringValue(HKEY_LOCAL_MACHINE, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Path);
        end;
      end;
    end;
  end;
end;
