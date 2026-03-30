unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureSignerService;

interface

uses
  Spring.Logging,
  Fido.Utilities,
  Fido.DesignPatterns.Retries,
  Spring,
  SysUtils,
  JSON,
  IniFiles,
  Classes,
  Spring.Collections,
  Fido.Mappers,
  DateUtils,
  FMX.Grid.Style,
  NetEncoding,
  System.Generics.Collections,
  System.Net.HttpClient,
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine,
  Fido.Collections,
  IOUtils,
  Windows,
  System.Net.URLClient,
  REST.JSON,
  Fido.JSON.Marshalling,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.InputDocuments.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureSignerService.Intf;

type
  TSignatureSignerServiceRepository = class(TInterfacedObject, ISignatureSignerServiceRepository)
  private
    const
      MaxRetries = 3;
      RetryInterval = 250;
  private
    FLogger: ILogger;
    FCreateSignatureDocumensoSiteDevelopersInsertCommandApi: ICreateSignatureDocumensoSiteDevelopersInsertCommandApi;
    FSendSignatureDocumensoSiteDevelopersInsertCommandApi: ISendSignatureDocumensoSiteDevelopersInsertCommandApi;
    FSignatureJobRequestsFactory: Func<ISignatureJobRequests>;
    FSignaturePDFFactory: Func<IPDFFileDocumensoSignature>;
    FConfigOptions: IConfigOptions;
    FRepository: ISignatureJobRequestsRepository;
  public
    function New: IPDFFileDocumensoSignature;
    procedure Save(const PDFFile: IPDFFileDocumensoSignature; const Req: ISignatureJobRequests);

    constructor Create(
        const CreateSignatureDocumensoSiteDevelopersInsertCommandApi:
            ICreateSignatureDocumensoSiteDevelopersInsertCommandApi;
        const SendSignatureDocumensoSiteDevelopersInsertCommandApi:
            ISendSignatureDocumensoSiteDevelopersInsertCommandApi;
        const SignatureJobRequestsFactory: Func<ISignatureJobRequests>;
        const SignaturePDFFactory: Func<IPDFFileDocumensoSignature>;
        const ConfigOptions: IConfigOptions;
        const Repository: ISignatureJobRequestsRepository
    );
  end;

implementation

constructor TSignatureSignerServiceRepository.Create(
    const CreateSignatureDocumensoSiteDevelopersInsertCommandApi:
        ICreateSignatureDocumensoSiteDevelopersInsertCommandApi;
    const SendSignatureDocumensoSiteDevelopersInsertCommandApi: ISendSignatureDocumensoSiteDevelopersInsertCommandApi;
    const SignatureJobRequestsFactory: Func<ISignatureJobRequests>;
    const SignaturePDFFactory: Func<IPDFFileDocumensoSignature>;
    const ConfigOptions: IConfigOptions;
    const Repository: ISignatureJobRequestsRepository
);
begin
  inherited Create;
  FCreateSignatureDocumensoSiteDevelopersInsertCommandApi :=
      Utilities.CheckNotNullAndSet(
          CreateSignatureDocumensoSiteDevelopersInsertCommandApi,
          'CreateSignatureDocumensoSiteDevelopersInsertCommandApi'
      );
  FSendSignatureDocumensoSiteDevelopersInsertCommandApi :=
      Utilities.CheckNotNullAndSet(
          SendSignatureDocumensoSiteDevelopersInsertCommandApi,
          'SendSignatureDocumensoSiteDevelopersInsertCommandApi'
      );
  FSignaturePDFFactory :=
      Utilities.CheckNotNullAndSet<Func<IPDFFileDocumensoSignature>>(SignaturePDFFactory, 'SignaturePDFFactory');
  FConfigOptions := Utilities.CheckNotNullAndSet(ConfigOptions, 'ConfigOptions');
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
end;

function TSignatureSignerServiceRepository.New: IPDFFileDocumensoSignature;
begin
  Result := FSignaturePDFFactory();
end;

procedure TSignatureSignerServiceRepository.Save(
    const PDFFile: IPDFFileDocumensoSignature;
    const Req: ISignatureJobRequests
);
var
  CertificateUsername: string;
  CertificatePassword: string;
  Payload: string;
  JsonObject: TJSONObject;
  EnvelopeIdObj: TJSONObject;
  IdValue: string;
  JsonStr: string;
  RecipientsApiList: IList<IRecipientApi>;
  RecipientsApi: IRecipientApi;
  SignatureRequestsConcrete: ISignatureJobRequests;
begin

  Payload := TInputDocument.FileToBase64Payload(Req.sourcepath);

  // Creazione della lista di destinatari per l'envelope
  RecipientsApiList := TCollections.CreateList<IRecipientApi>;

  // Serializzazione dei destinatari
  PDFFile.Recipients.ForEach(
      procedure(const Recipients: ISignRecipient)
      var
        RecipientsApi: IRecipientApi;
      begin
        RecipientsApi := TRecipientApi.Create(Recipients.Email, Recipients.Name, Recipients.Role);
        RecipientsApiList.Add(RecipientsApi);
      end
  );
  try

    // Crea il payload JSON per l'envelope
    JsonStr :=
        FCreateSignatureDocumensoSiteDevelopersInsertCommandApi
            .Execute(TSignatureEnvelopeDTO.Create(PDFFile.DocumentType, PDFFile.Title, RecipientsApiList.AsReadOnly));

    // Parsing della risposta JSON
    JsonObject := TJSONObject.ParseJSONValue(JsonStr) as TJSONObject;
    if not Assigned(JsonObject) then
      raise Exception.Create('JSON non valido');

    try
      EnvelopeIdObj := JsonObject.GetValue('envelopeId') as TJSONObject;
      if not Assigned(EnvelopeIdObj) then
        raise Exception.Create('Campo "envelopeId" non trovato');

      IdValue := EnvelopeIdObj.GetValue<string>('envelopeId');

      FSendSignatureDocumensoSiteDevelopersInsertCommandApi.Execute(TEnvelopeDistributeApi.Create(IdValue));

      SignatureRequestsConcrete := Req;

      SignatureRequestsConcrete.Setsigned_at(Now);
      FRepository.Update(SignatureRequestsConcrete);

    finally
      JsonObject.Free;
    end;

  except
    on E: Exception do begin
      raise ESignatureSignerServiceRepositoryException
          .CreateFmt('Error sending data to e-signature: %s (%s)', [E.Message, E.ClassName]);
    end;
  end;
end;

end.
