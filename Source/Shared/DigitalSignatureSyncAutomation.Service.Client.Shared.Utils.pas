unit DigitalSignatureSyncAutomation.Service.Client.Shared.Utils;

interface

uses
  Spring,
  Spring.Collections,
  System.StrUtils,
  System.SysUtils,
  System.IOUtils,
  Fido.Db.Migrations.Model.Intf,
  FireDAC.Comp.UI,
  FireDAC.UI.Intf,
  FireDAC.Stan.Def,
  FireDAC.ConsoleUI.Wait,
  System.DateUtils,
  NetEncoding,
  Fido.Api.Client.VirtualApi.Call,
  AnsiStrings,
  FireDAC.Phys.SQLite,
  IniFiles,
  Types,
  Math;

type
  Utils = record
  type
    Db = record
      class function InitializeFireDacCursor(const Console: Boolean = False)
        : TFDGUIxWaitCursor; static;
    end;

    DbMigrations = record
      class procedure Run(const MigrationsModel
        : IDatabaseMigrationsModel); static;
    end;

    Authorization = record
      class procedure InitCall(const Call: TClientVirtualApiCall); static;
      class function LoadBearerToken: string; static;
    end;

    Convertions = record
      class function FileToByteArray(const FileName: string)
        : TByteDynArray; static;
    end;
  end;

implementation

{ Utils.Db }

class function Utils.Db.InitializeFireDacCursor(const Console: Boolean)
  : TFDGUIxWaitCursor;
var
  DGUIxWaitCursor: TFDGUIxWaitCursor;
begin
  DGUIxWaitCursor := TFDGUIxWaitCursor.Create(nil);
  DGUIxWaitCursor.ScreenCursor := gcrNone;

  result := DGUIxWaitCursor;
end;

{ Utils.DbMigrations }

class procedure Utils.DbMigrations.Run(const MigrationsModel
  : IDatabaseMigrationsModel);
begin
{$IF defined(SQLSERVER)}
  MigrationsModel.ExecSQL
    ('if not exists (select * from sysobjects where name=''GPH_dbmigrations'' and xtype=''U'') create table GPH_dbmigrations (filename nvarchar(100) not null);');
{$ENDIF}
{$IF defined(SQLITE)}
  MigrationsModel.ExecSQL
    ('create table if not exists xdbmigrations (filename varchar(100) unique not null);');
{$ENDIF}
  MigrationsModel.Run;
end;

{ Utils.Authorization }

class procedure Utils.Authorization.InitCall(const Call: TClientVirtualApiCall);
var
  Token: string;
  FileIni: TMemIniFile;
  RawToken: string;
  FileName: string;
begin
  Call.Timeout := 0;

  FileName := ExtractFilePath(ParamStr(0)) +
    'OpenAPIDocSign.Service.Client.ini';
  FileIni := TMemIniFile.Create(FileName);
  try
    RawToken := FileIni.ReadString('Authorization', 'Bearer', '');
  finally
    FileIni.Free;
  end;

  if RawToken.IsEmpty then
    raise Exception.Create('Token non trovato nel file INI!');

  Token := 'Bearer ' + RawToken;

  Call.SetParameter(TClientVirtualApiCallParameterKind.pkHeader,
    'Authorization', Token);

end;

{ Utils.Convertions }

class function Utils.Convertions.FileToByteArray(const FileName: string)
  : TByteDynArray;
const
  BLOCK_SIZE = 1024;
var
  BytesRead, BytesToWrite, Count: integer;
  F: file of Byte;
  pTemp: Pointer;
begin
  AssignFile(F, FileName);
  Reset(F);
  try
    Count := FileSize(F);
    SetLength(result, Count);
    pTemp := @result[0];
    BytesRead := BLOCK_SIZE;
    while (BytesRead = BLOCK_SIZE) do
    begin
      BytesToWrite := Min(Count, BLOCK_SIZE);
      BlockRead(F, pTemp^, BytesToWrite, BytesRead);
      pTemp := Pointer(LongInt(pTemp) + BLOCK_SIZE);
      Count := Count - BytesRead;
    end;
  finally
    CloseFile(F);
  end;
end;

class function Utils.Authorization.LoadBearerToken: string;
var
  FileIni: TMemIniFile;
  RawToken, FileName: string;

begin
  FileName := ExtractFilePath(ParamStr(0)) +
    'OpenAPIDocSign.Service.Client.ini';
  FileIni := TMemIniFile.Create(FileName);
  try
    RawToken := FileIni.ReadString('Authorization', 'Bearer', '');
  finally
    FileIni.Free;
  end;
  if RawToken.Trim.IsEmpty then
    raise Exception.Create('Token non trovato nel file INI!');
  result := 'Bearer ' + RawToken;
end;

end.
