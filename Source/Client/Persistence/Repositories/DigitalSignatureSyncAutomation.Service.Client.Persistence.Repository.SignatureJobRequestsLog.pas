unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequestsLog;

interface

uses
  Spring,
  Fido.Utilities,
  DateUtils,
  SysUtils,
  Fido.Mappers,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf;

type
  TSignatureJobRequestsLogRepository = class(TInterfacedObject, ISignatureJobRequestsLogRepository)
  private
    FSignatureJobRequestsLogLastIdQuery: ISignatureJobRequestsLogLastIdQuery;
    FInsertSignatureJobRequestsLogCommand: IInsertSignatureJobRequestsLogCommand;
    FSignatureJobRequestsLogListFactory: Func<ISignatureJobRequestsLog>;
  public
    function New: ISignatureJobRequestsLog;
    function Store(const Value: ISignatureJobRequestsLog): ISignatureJobRequestsLog;

    constructor Create(
        const SignatureJobRequestsLogListFactory: Func<ISignatureJobRequestsLog>;
        const SignatureJobRequestsLogLastIdQuery: ISignatureJobRequestsLogLastIdQuery;
        const InsertJobSignatureRequestsLogCommand: IInsertSignatureJobRequestsLogCommand
    );
  end;

implementation

constructor TSignatureJobRequestsLogRepository.Create(
    const SignatureJobRequestsLogListFactory: Func<ISignatureJobRequestsLog>;
    const SignatureJobRequestsLogLastIdQuery: ISignatureJobRequestsLogLastIdQuery;
    const InsertJobSignatureRequestsLogCommand: IInsertSignatureJobRequestsLogCommand
);
begin
  inherited Create;
  FSignatureJobRequestsLogListFactory :=
      Utilities.CheckNotNullAndSet<Func<ISignatureJobRequestsLog>>(
          SignatureJobRequestsLogListFactory,
          'SignatureJobRequestsLogListFactory'
      );
  FSignatureJobRequestsLogLastIdQuery :=
      Utilities.CheckNotNullAndSet(SignatureJobRequestsLogLastIdQuery, 'SignatureJobRequestsLogLastIdQuery');
  FInsertSignatureJobRequestsLogCommand :=
      Utilities.CheckNotNullAndSet(InsertJobSignatureRequestsLogCommand, 'InsertJobSignatureRequestsLogCommand');
end;

function TSignatureJobRequestsLogRepository.New: ISignatureJobRequestsLog;
begin
  Result := FSignatureJobRequestsLogListFactory();
end;

function TSignatureJobRequestsLogRepository.Store(const Value: ISignatureJobRequestsLog): ISignatureJobRequestsLog;
var
{$IFDEF SQLITE}
  NewID: Integer;
{$ENDIF}
  NewSignatureRequestsLog: ISignatureJobRequestsLog;
begin
  Guard.CheckNotNull(Value, 'SignatureRequestsLog is nil');

{$IFDEF SQLITE}
  NewID := FSignatureJobRequestsLogLastIdQuery.Open;
{$ENDIF}
  try
    if FInsertSignatureJobRequestsLogCommand.Execute(
{$IFDEF SQLITE}
            NewID,
{$ENDIF}
            Value.code,
            Value.message,
            Value.level,
            Value.job_id)
        <= 0 then
      raise ESignatureJobRequestsLogRepositoryException.CreateFmt('Failed to insert log with ID %d', [Value.ID]);

  except
    on E: Exception do
      raise ESignatureJobRequestsLogRepositoryException
          .CreateFmt('Database error adding log code with ID: %d (%s)', [Value.ID, E.Message]);
  end;
  NewSignatureRequestsLog := FSignatureJobRequestsLogListFactory();
{$IFDEF SQLITE}
  NewSignatureRequestsLog.SetID(NewID);
{$ENDIF}
  NewSignatureRequestsLog.Setcode(Value.code);
  NewSignatureRequestsLog.Setmessage(Value.message);
  NewSignatureRequestsLog.Setlevel(Value.level);
  NewSignatureRequestsLog.Setjob_id(Value.job_id);

  Result := NewSignatureRequestsLog;
end;

end.
