unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequests;

interface

uses
  Spring.Collections,
  Spring,
  Fido.Utilities,
  Fido.Mappers,
  DateUtils,
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequests.Intf;

type
  TSignatureJobRequestsRepository = class(TInterfacedObject, ISignatureJobRequestsRepository)
  private
    FSignatureJobRequestsFactory: Func<ISignatureJobRequests>;
    FSignatureJobRequestsListQuery: ISignatureJobRequestsListQuery;
    FSignatureJobRequestsUpdateCommand: ISignatureJobRequestsUpdateCommand;
    FPDFByIdQueryCommand: IPDFByIdQuery;
  // FPDFByExternalIdQueryCommand: IPDFByExternalIdQuery;

  public
    function GetList: IReadOnlyList<ISignatureJobRequests>;
    procedure Update(const Value: ISignatureJobRequests);
    function GetPDFById(const Value: Integer): ISignatureJobRequests;
    function GetPDFByExternalId(const Value: string): ISignatureJobRequests;

    constructor Create(
        const SignatureJobRequestsFactory: Func<ISignatureJobRequests>;
        const SignatureJobRequestsListQuery: ISignatureJobRequestsListQuery;
        const PDFByIdQueryCommand: IPDFByIdQuery;
        //        const PDFByExternalIdQueryCommand: IPDFByExternalIdQuery;
        const SignatureJobRequestsUpdateCommand: ISignatureJobRequestsUpdateCommand
    );

  end;

implementation

constructor TSignatureJobRequestsRepository.Create(
    const SignatureJobRequestsFactory: Func<ISignatureJobRequests>;
    const SignatureJobRequestsListQuery: ISignatureJobRequestsListQuery;
    const PDFByIdQueryCommand: IPDFByIdQuery;
    //        const PDFByExternalIdQueryCommand: IPDFByExternalIdQuery;
    const SignatureJobRequestsUpdateCommand: ISignatureJobRequestsUpdateCommand
);
begin
  inherited Create;
  FSignatureJobRequestsFactory :=
      Utilities
          .CheckNotNullAndSet<Func<ISignatureJobRequests>>(SignatureJobRequestsFactory, 'SignatureJobRequestsFactory');
  FSignatureJobRequestsListQuery :=
      Utilities.CheckNotNullAndSet(SignatureJobRequestsListQuery, 'SignatureJobRequestsListQuery');
  FSignatureJobRequestsUpdateCommand :=
      Utilities.CheckNotNullAndSet(SignatureJobRequestsUpdateCommand, 'SignatureJobRequestsUpdateCommand');
  FPDFByIdQueryCommand := Utilities.CheckNotNullAndSet(PDFByIdQueryCommand, 'PDFByIdQueryCommand');
  //  FPDFByExternalIdQueryCommand :=
  //      Utilities.CheckNotNullAndSet(PDFByExternalIdQueryCommand, 'PDFByExternalIdQueryCommand');
end;

function TSignatureJobRequestsRepository.GetList: IReadOnlyList<ISignatureJobRequests>;
var
  Entity: ISignatureJobRequests;
  EntityDTO: ISignatureJobRequestsDTO;
  List: IList<ISignatureJobRequests>;
begin
  List := TCollections.CreateList<ISignatureJobRequests>;

  for EntityDTO in FSignatureJobRequestsListQuery.Open do begin
    Entity := FSignatureJobRequestsFactory();
    Mappers.Map(EntityDTO, Entity);
    List.Add(Entity);
  end;

  Result := List.AsReadOnly;
end;

function TSignatureJobRequestsRepository.GetPDFByExternalId(const Value: string): ISignatureJobRequests;
var
  Items: IReadOnlyList<ISignatureJobRequestsDTO>;
begin
  Result := nil;
  try
    // Items := FPDFByExternalIdQueryCommand.Open(Value);

    if Items.Count <> 1 then
      raise ESignatureJobRequestsRepositoryException.CreateFmt('%d PDF trovati per id #%d.', [Items.Count, Value]);

    Result := FSignatureJobRequestsFactory();
    Mappers.Map(Items[0], Result);
  except
    on E: Exception do
      raise ESignatureJobRequestsRepositoryException
          .CreateFmt('PDF #%d non trovato a causa del seguente errore: %s', [Value, E.Message]);
  end;
end;

function TSignatureJobRequestsRepository.GetPDFById(const Value: Integer): ISignatureJobRequests;
var
  Items: IReadOnlyList<ISignatureJobRequestsDTO>;
begin
  Result := nil;
  try
    Items := FPDFByIdQueryCommand.Open(Value);

    if Items.Count <> 1 then
      raise ESignatureJobRequestsRepositoryException.CreateFmt('%d PDF trovati per id #%d.', [Items.Count, Value]);

    Result := FSignatureJobRequestsFactory();
    Mappers.Map(Items[0], Result);
  except
    on E: Exception do
      raise ESignatureJobRequestsRepositoryException
          .CreateFmt('PDF #%d non trovato a causa del seguente errore: %s', [Value, E.Message]);
  end;
end;

procedure TSignatureJobRequestsRepository.Update(const Value: ISignatureJobRequests);
begin
  Spring.Guard.CheckNotNull(Value, 'Value');

  try
    // if FSignatureJobRequestsUpdateCommand.Execute(Value.ID, Value.status, DateToISO8601(Value.Signed_At)) = 0 then
    raise ESignatureJobRequestsRepositoryException.CreateFmt('Signature Requests "%d" not updated', [Value.ID]);
  except
    on E: Exception do
      raise ESignatureJobRequestsRepositoryException
          .CreateFmt('Database error updating Signature Requests entry "%d": %s', [Value.ID, E.Message]);
  end;
end;

initialization

  Mappers.RegisterMapper<ISignatureJobRequestsDTO, ISignatureJobRequests>(
      procedure(const Source: ISignatureJobRequestsDTO; var Destination: ISignatureJobRequests)
      begin
        //        Destination.SetID(Source.ID);
        //        Destination.SetTipoApi(Source.TipoApi);
        //        Destination.SetStato(Source.Stato);
        //        Destination.SetFileInput(Source.FileInput);
        //        if not Source.DateIns.Trim.IsEmpty then
        //          Destination.SetDateIns(ISO8601ToDate(Source.DateIns));
        //        if not Source.DateFirma.Trim.IsEmpty then
        //          Destination.SetDateFirma(ISO8601ToDate(Source.DateFirma));
        //        Destination.SetFirmatari(Source.Firmatari);
        //        Destination.SetMAX_RUN(Source.MAX_RUN);
        //        Destination.SetACTUAL_RUN(Source.ACTUAL_RUN);
        //        Destination.SetExternalID(Source.ExternalID);
        //        Destination.SetFamily(Source.Family);
        //        Destination.SetFidd(Source.Fidd);
        //        Destination.SetUpdateFields(Source.UpdateFields);
        Destination.Setid(source.id);
        Destination.Setsourcepath(source.sourcepath);
        destination.Setstatus(TSignatureJobRequestsStatus(source.status));
        destination.Setattempts(Source.attempts);
        destination.Setmax_attempts(source.max_attempts);
        destination.Setsigned_path(source.signed_path);
        destination.Setlast_error(source.last_error);
        destination.Setcreated_at(source.created_at);
        destination.Setsigned_at(source.signed_at);
      end
  );

end.
