unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.
  SignatureJobRequests;

interface

uses
  Spring.Collections,
  Spring,
  Fido.Utilities,
  Fido.Mappers,
  DateUtils,
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.
    SignatureJobRequests.Intf;

type
  TSignatureJobRequestsRepository = class(TInterfacedObject,
    ISignatureJobRequestsRepository)
  private
    FSignatureRequestsFactory: Func<ISignatureRequests>;
    FSignatureRequestsListQuery: ISignatureRequestsListQuery;
    FSignatureRequestsUpdateCommand: ISignatureRequestsUpdateCommand;
    FPDFByIdQueryCommand: IPDFByIdQuery;
    FPDFByExternalIdQueryCommand: IPDFByExternalIdQuery;
  public
    function GetList: IReadOnlyList<ISignatureRequests>;
    procedure Update(const Value: ISignatureRequests);
    function GetPDFById(const Value: Integer): ISignatureRequests;
    function GetPDFByExternalId(const Value: string): ISignatureRequests;

    constructor Create(const SignatureRequestsFactory: Func<ISignatureRequests>;
      const SignatureRequestsListQuery: ISignatureRequestsListQuery;
      const PDFByIdQueryCommand: IPDFByIdQuery;
      const PDFByExternalIdQueryCommand: IPDFByExternalIdQuery;
      const SignatureRequestsUpdateCommand: ISignatureRequestsUpdateCommand);

  end;

implementation

constructor TSignatureRequestsRepository.Create(const SignatureRequestsFactory
  : Func<ISignatureRequests>; const SignatureRequestsListQuery
  : ISignatureRequestsListQuery; const PDFByIdQueryCommand: IPDFByIdQuery;
  const PDFByExternalIdQueryCommand: IPDFByExternalIdQuery;
  const SignatureRequestsUpdateCommand: ISignatureRequestsUpdateCommand);
begin
  inherited Create;
  FSignatureRequestsFactory := Utilities.CheckNotNullAndSet < Func <
    ISignatureRequests >> (SignatureRequestsFactory,
    'SignatureRequestsFactory');
  FSignatureRequestsListQuery := Utilities.CheckNotNullAndSet
    (SignatureRequestsListQuery, 'SignatureRequestsListQuery');
  FSignatureRequestsUpdateCommand := Utilities.CheckNotNullAndSet
    (SignatureRequestsUpdateCommand, 'SignatureRequestsUpdateCommand');
  FPDFByIdQueryCommand := Utilities.CheckNotNullAndSet(PDFByIdQueryCommand,
    'PDFByIdQueryCommand');
  FPDFByExternalIdQueryCommand := Utilities.CheckNotNullAndSet
    (PDFByExternalIdQueryCommand, 'PDFByExternalIdQueryCommand');
end;

function TSignatureRequestsRepository.GetList
  : IReadOnlyList<ISignatureRequests>;
var
  Entity: ISignatureRequests;
  EntityDTO: ISignatureRequestsDTO;
  List: IList<ISignatureRequests>;
begin
  List := TCollections.CreateList<ISignatureRequests>;

  for EntityDTO in FSignatureRequestsListQuery.Open do
  begin
    Entity := FSignatureRequestsFactory();
    Mappers.Map(EntityDTO, Entity);
    List.Add(Entity);
  end;

  Result := List.AsReadOnly;
end;

function TSignatureRequestsRepository.GetPDFByExternalId(const Value: string)
  : ISignatureRequests;
var
  Items: IReadOnlyList<ISignatureRequestsDTO>;
begin
  Result := nil;
  try
    Items := FPDFByExternalIdQueryCommand.Open(Value);

    if Items.Count <> 1 then
      raise ESignatureRequestsRepository.CreateFmt('%d PDF trovati per id #%d.',
        [Items.Count, Value]);

    Result := FSignatureRequestsFactory();
    Mappers.Map(Items[0], Result);
  except
    on E: Exception do
      raise ESignatureRequestsRepository.CreateFmt
        ('PDF #%d non trovato a causa del seguente errore: %s',
        [Value, E.Message]);
  end;
end;

function TSignatureRequestsRepository.GetPDFById(const Value: Integer)
  : ISignatureRequests;
var
  Items: IReadOnlyList<ISignatureRequestsDTO>;
begin
  Result := nil;
  try
    Items := FPDFByIdQueryCommand.Open(Value);

    if Items.Count <> 1 then
      raise ESignatureRequestsRepository.CreateFmt('%d PDF trovati per id #%d.',
        [Items.Count, Value]);

    Result := FSignatureRequestsFactory();
    Mappers.Map(Items[0], Result);
  except
    on E: Exception do
      raise ESignatureRequestsRepository.CreateFmt
        ('PDF #%d non trovato a causa del seguente errore: %s',
        [Value, E.Message]);
  end;
end;

procedure TSignatureRequestsRepository.Update(const Value: ISignatureRequests);
begin
  Spring.Guard.CheckNotNull(Value, 'Value');

  try
    if FSignatureRequestsUpdateCommand.Execute(Value.ID, Value.Stato,
      DateToISO8601(Value.DateFirma), Value.ACTUAL_RUN, Value.ExternalID) = 0
    then
      raise ESignatureRequestsRepository.CreateFmt
        ('Signature Requests "%d" not updated', [Value.ID]);
  except
    on E: Exception do
      raise ESignatureRequestsRepository.CreateFmt
        ('Database error updating Signature Requests entry "%d": %s',
        [Value.ID, E.Message]);
  end;
end;

initialization

Mappers.RegisterMapper<ISignatureRequestsDTO, ISignatureRequests>(
  procedure(const Source: ISignatureRequestsDTO;
    var Destination: ISignatureRequests)
  begin
    Destination.SetID(Source.ID);
    Destination.SetTipoApi(Source.TipoApi);
    Destination.SetStato(Source.Stato);
    Destination.SetFileInput(Source.FileInput);
    if not Source.DateIns.Trim.IsEmpty then
      Destination.SetDateIns(ISO8601ToDate(Source.DateIns));
    if not Source.DateFirma.Trim.IsEmpty then
      Destination.SetDateFirma(ISO8601ToDate(Source.DateFirma));
    Destination.SetFirmatari(Source.Firmatari);
    Destination.SetMAX_RUN(Source.MAX_RUN);
    Destination.SetACTUAL_RUN(Source.ACTUAL_RUN);
    Destination.SetExternalID(Source.ExternalID);
    Destination.SetFamily(Source.Family);
    Destination.SetFidd(Source.Fidd);
    Destination.SetUpdateFields(Source.UpdateFields);
  end);

end.
