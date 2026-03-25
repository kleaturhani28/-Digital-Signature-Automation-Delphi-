unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.
  SignatureJobRequestsLog;

interface

uses
  Spring,
  Fido.Utilities,
  DateUtils,
  SysUtils,
  Fido.Mappers;

type
  TSignatureJobRequestsLogRepository = class(TInterfacedObject,
    ISignatureJobRequestsLogRepository)
  private
    FSignatureRequestsLogLastIdQuery: ISignatureRequestsLogLastIdQuery;
    FInsertSignatureRequestsLogCommand: IInsertSignatureRequestsLogCommand;
    FSignatureRequestsLogListFactory: Func<ISignatureRequestsLog>;
  public
    function New: ISignatureRequestsLog;
    function Store(const Value: ISignatureRequestsLog): ISignatureRequestsLog;

    constructor Create(const SignatureRequestsLogListFactory
      : Func<ISignatureRequestsLog>; const SignatureRequestsLogLastIdQuery
      : ISignatureRequestsLogLastIdQuery;
      const InsertSignatureRequestsLogCommand
      : IInsertSignatureRequestsLogCommand);
  end;

implementation

constructor TSignatureRequestsLogRepository.Create
  (const SignatureRequestsLogListFactory: Func<ISignatureRequestsLog>;
  const SignatureRequestsLogLastIdQuery: ISignatureRequestsLogLastIdQuery;
  const InsertSignatureRequestsLogCommand: IInsertSignatureRequestsLogCommand);
begin
  inherited Create;
  FSignatureRequestsLogListFactory := Utilities.CheckNotNullAndSet < Func <
    ISignatureRequestsLog >> (SignatureRequestsLogListFactory,
    'SignatureRequestsLogListFactory');
  FSignatureRequestsLogLastIdQuery := Utilities.CheckNotNullAndSet
    (SignatureRequestsLogLastIdQuery, 'SignatureRequestsLogLastIdQuery');
  FInsertSignatureRequestsLogCommand := Utilities.CheckNotNullAndSet
    (InsertSignatureRequestsLogCommand, 'InsertSignatureRequestsLogCommand');
end;

function TSignatureRequestsLogRepository.New: ISignatureRequestsLog;
begin
  Result := FSignatureRequestsLogListFactory();
end;

function TSignatureRequestsLogRepository.Store(const Value
  : ISignatureRequestsLog): ISignatureRequestsLog;
var
{$IFDEF SQLITE}
  NewID: Integer;
{$ENDIF}
  NewSignatureRequestsLog: ISignatureRequestsLog;
begin
  Guard.CheckNotNull(Value, 'SignatureRequestsLog is nil');

{$IFDEF SQLITE}
  NewID := FSignatureRequestsLogLastIdQuery.Open;
{$ENDIF}
  try
    if FInsertSignatureRequestsLogCommand.Execute(
{$IFDEF SQLITE}
      NewID,
{$ENDIF}
      Value.ERROR_CODE, Value.ERROR_MESSAGE, DateToISO8601(Value.DATE_RUN),
      Value.ID_Signature_Requests) <= 0 then
      raise ESignatureRequestsLogRepositoryException.CreateFmt
        ('Failed to insert log with ID %d', [Value.ID]);

  except
    on E: Exception do
      raise ESignatureRequestsLogRepositoryException.CreateFmt
        ('Database error adding log code with ID: %d (%s)',
        [Value.ID, E.Message]);
  end;
  NewSignatureRequestsLog := FSignatureRequestsLogListFactory();
{$IFDEF SQLITE}
  NewSignatureRequestsLog.SetID(NewID);
{$ENDIF}
  NewSignatureRequestsLog.SetERROR_CODE(Value.ERROR_CODE);
  NewSignatureRequestsLog.SetERROR_MESSAGE(Value.ERROR_MESSAGE);
  NewSignatureRequestsLog.SetDATE_RUN(Value.DATE_RUN);
  NewSignatureRequestsLog.SetID_Signature_Requests(Value.ID_Signature_Requests);

  Result := NewSignatureRequestsLog;
end;

initialization

Mappers.RegisterMapper<ISignatureRequestsLogDTO, ISignatureRequestsLog>(
  procedure(const Source: ISignatureRequestsLogDTO;
    var Destination: ISignatureRequestsLog)
  begin
    Destination.SetID(Source.ID);
    Destination.SetERROR_CODE(Source.ERROR_CODE);
    Destination.SetERROR_MESSAGE(Source.ERROR_MESSAGE);
    Destination.SetDATE_RUN(ISO8601ToDate(Source.DATE_RUN));
    Destination.SetID_Signature_Requests(Source.ID_Signature_Requests);
  end);

end.
