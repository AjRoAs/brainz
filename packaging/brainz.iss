; Built by CI: ISCC /DVersion=x.y.z /DRuntime=path\to\vcruntime140.dll packaging\brainz.iss
[Setup]
AppId=AjRoAs.brainz
AppName=brainz
AppVersion={#Version}
AppPublisher=AjRoAs
AppPublisherURL=https://ajroas.github.io/brainz/
DefaultDirName={autopf}\brainz
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
ChangesEnvironment=yes
SetupIconFile=packaging\brainz.ico
UninstallDisplayIcon={app}\brainz.ico
WizardStyle=modern
SourceDir=..
OutputDir=.
OutputBaseFilename=brainz-windows-x86_64-setup

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Files]
Source: "brainz.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Runtime}"; DestDir: "{app}"; Flags: ignoreversion
Source: "packaging\brainz.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.es.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\brainz"; Filename: "{app}\brainz.exe"; IconFilename: "{app}\brainz.ico"

[Registry]
Root: HKCU; Subkey: "Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}"; Check: NotInPath

[Code]
{ The user's Path between semicolons, so that every entry is found as ;entry; }
function UserPath: String;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', Result) then
    Result := '';
  Result := ';' + Result + ';';
end;

function PathPosition: Integer;
begin
  Result := Pos(Uppercase(';' + ExpandConstant('{app}') + ';'), Uppercase(UserPath));
end;

function NotInPath: Boolean;
begin
  Result := PathPosition = 0;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Path: String;
begin
  if (CurUninstallStep = usPostUninstall) and (PathPosition > 0) then
  begin
    Path := UserPath;
    Delete(Path, PathPosition, Length(ExpandConstant('{app}')) + 1);
    RegWriteExpandStringValue(HKCU, 'Environment', 'Path', Copy(Path, 2, Length(Path) - 2));
  end;
end;
