unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.
  SignatureSignerService;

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
  OpenAPIDocSign.Service.Client.Shared.CommandLine,
  Fido.Collections,
  IOUtils,
  Windows,
  System.Net.URLClient,
  REST.JSON,
  Fido.JSON.Marshalling;

type
  TSignatureSignerServiceRepository = class(TInterfacedObject,
    ISignatureSignerServiceRepository)
  private const
    MaxRetries = 3;
    RetryInterval = 250;
  private
    FLogger: ILogger;
    FSignatureOpenAPIInsertCommandApi: ISignatureOpenAPIInsertCommandApi;
    FSignatureRequestsFactory: Func<ISignatureRequests>;
    FSignaturePDFFactory: Func<ISignaturePDF>;
    FConfigOptions: IConfigOptions;
    FRepository: ISignatureRequestsRepository;
  public
    function New: ISignaturePDF;
    procedure Save(const PDFFile: ISignaturePDF; const Req: ISignatureRequests);

    constructor Create(const SignatureOpenAPIInsertCommandApi
      : ISignatureOpenAPIInsertCommandApi;
      const SignatureRequestsFactory: Func<ISignatureRequests>;
      const SignaturePDFFactory: Func<ISignaturePDF>;
      const ConfigOptions: IConfigOptions; const Logger: ILogger;
      const Repository: ISignatureRequestsRepository);
  end;

implementation

constructor TSignatureOpenAPIRepository.Create
  (const SignatureOpenAPIInsertCommandApi: ISignatureOpenAPIInsertCommandApi;
  const SignatureRequestsFactory: Func<ISignatureRequests>;
  const SignaturePDFFactory: Func<ISignaturePDF>;
  const ConfigOptions: IConfigOptions; const Logger: ILogger;
  const Repository: ISignatureRequestsRepository);
begin
  inherited Create;
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
  FSignatureOpenAPIInsertCommandApi := Utilities.CheckNotNullAndSet
    (SignatureOpenAPIInsertCommandApi, 'SignatureOpenAPIInsertCommandApi');
  FSignatureRequestsFactory := Utilities.CheckNotNullAndSet < Func <
    ISignatureRequests >> (SignatureRequestsFactory,
    'SignatureRequestsFactory');
  FSignaturePDFFactory := Utilities.CheckNotNullAndSet < Func < ISignaturePDF >>
    (SignaturePDFFactory, 'SignaturePDFFactory');
  FConfigOptions := Utilities.CheckNotNullAndSet(ConfigOptions,
    'ConfigOptions');
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
end;

function TSignatureOpenAPIRepository.New: ISignaturePDF;
begin
  Result := FSignaturePDFFactory();
end;

procedure TSignatureOpenAPIRepository.Save(const PDFFile: ISignaturePDF;
  const Req: ISignatureRequests);
var
  CertificateUsername: string;
  CertificatePassword: string;
  Payload: string;
  JsonObject: TJSONObject;
  DataObj: TJSONObject;
  IdValue: string;
  JsonStr: string;
  SignatureRequestsConcrete: ISignatureRequests;
begin

  CertificateUsername := Req.Firmatari.Username;
  CertificatePassword := Req.Firmatari.Password;

  Payload := TInputDocument.FileToBase64Payload(Req.FileInput);

  try

    JsonStr := FSignatureOpenAPIInsertCommandApi.Execute
      (TSignaturePDFDTO.Create(Payload, CertificateUsername,
      CertificatePassword, PDFFile.Title, PDFFile.Description,
      PDFFile.SignatureType, PDFFile.Callback));

    JsonObject := TJSONObject.ParseJSONValue(JsonStr) as TJSONObject;
    if not Assigned(JsonObject) then
      raise Exception.Create('JSON non valido');

    try
      DataObj := JsonObject.GetValue('data') as TJSONObject;
      if not Assigned(DataObj) then
        raise Exception.Create('Campo "data" non trovato');

      IdValue := DataObj.GetValue<string>('id');

      SignatureRequestsConcrete := Req;
      SignatureRequestsConcrete.SetExternalID(IdValue);
      SignatureRequestsConcrete.SetDateFirma(Now);
      FRepository.Update(SignatureRequestsConcrete);

    finally
      JsonObject.Free;
    end;

  except
    on E: Exception do
    begin
      raise ESignatureOpenAPIRepository.CreateFmt
        ('Error sending data to e-signature: %s (%s)',
        [E.Message, E.ClassName]);
    end;
  end;
end;

end.
