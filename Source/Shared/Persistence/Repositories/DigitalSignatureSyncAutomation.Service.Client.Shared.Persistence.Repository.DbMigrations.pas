unit DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.
  Repository.DbMigrations;

interface

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,

  Spring,
  Spring.Collections,

  Fido.Utilities,
  Fido.DB.Connections.FireDAC,
  Fido.DB.Migrations.Repository.Intf;

type
  TDatabaseMigrationsRepository = class(TInterfacedObject,
    IDatabaseMigrationsRepository)
  private
    FDBConnections: TFireDacConnections;
    FDatabaseName: string;

  public
    constructor Create(const DBConnections: TFireDacConnections;
      const DatabaseName: string);

    function GetOldDBMigrations: ISet<string>;
    procedure SaveDBMigration(const FileName: string);

    procedure ExecSql(const Sql: string);
  end;

implementation

{ TDatabaseMigrationsRepository }

constructor TDatabaseMigrationsRepository.Create(const DBConnections
  : TFireDacConnections; const DatabaseName: string);
begin
  inherited Create;

  FDBConnections := Utilities.CheckNotNullAndSet(DBConnections,
    'DBConnections');
  FDatabaseName := DatabaseName;
end;

procedure TDatabaseMigrationsRepository.ExecSql(const Sql: string);
begin
  FDBConnections.GetCurrent.ExecSql(Sql);
end;

function TDatabaseMigrationsRepository.GetOldDBMigrations: ISet<string>;
var
  Query: Shared<TFDQuery>;
begin
  Result := TCollections.CreateSet<string>;
  Query := TFDQuery.Create(nil);
  Query.Value.Connection := FDBConnections.GetCurrent;
  Query.Value.Sql.Text := Format('select filename from GPH_dbmigrations',
    [FDatabaseName]);
  Query.Value.Open;
  while not Query.Value.Eof do
  begin
    Result.Add(Query.Value.FieldValues['filename']);
    Query.Value.Next;
  end;
end;

procedure TDatabaseMigrationsRepository.SaveDBMigration(const FileName: string);
begin
{$IFDEF SQLITE}
  FDBConnections.GetCurrent.ExecSql
    (Format('insert into GPH_dbmigrations (filename) values("%s")',
    [FileName]));
{$ENDIF}
{$IFDEF SQLSERVER}
  FDBConnections.GetCurrent.ExecSql
    (Format('insert into GPH_dbmigrations (filename) values(%s)',
    [FileName.QuotedString]));
{$ENDIF}
end;

end.
