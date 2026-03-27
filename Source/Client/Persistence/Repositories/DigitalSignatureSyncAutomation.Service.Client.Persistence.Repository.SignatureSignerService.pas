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
  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.InputDocuments.Intf;

type
  TSignatureSignerServiceRepository = class(TInterfacedObject, ISignatureSignerServiceRepository)
  private
    const
      MaxRetries = 3;
      RetryInterval = 250;
  private
    FLogger: ILogger;
    //  FSignatureOpenAPIInsertCommandApi: ISignatureOpenAPIInsertCommandApi;
    FSignatureJobRequestsFactory: Func<ISignatureJobRequests>;
    FSignaturePDFFactory: Func<IPDFFileSignature>;
    FConfigOptions: IConfigOptions;
    FRepository: ISignatureJobRequestsRepository;
  public
    function New: IPDFFileSignature;
    procedure Save(const PDFFile: IPDFFileSignature; const Req: ISignatureJobRequests);

    constructor Create(
        // const SignatureOpenAPIInsertCommandApi: ISignatureOpenAPIInsertCommandApi;
        const SignatureJobRequestsFactory: Func<ISignatureJobRequests>;
        const SignaturePDFFactory: Func<IPDFFileSignature>;
        const ConfigOptions: IConfigOptions;
        const Repository: ISignatureJobRequestsRepository
    );
  end;

implementation

constructor TSignatureSignerServiceRepository.Create(
    // const SignatureOpenAPIInsertCommandApi: ISignatureOpenAPIInsertCommandApi;
    const SignatureJobRequestsFactory: Func<ISignatureJobRequests>;
    const SignaturePDFFactory: Func<IPDFFileSignature>;
    const ConfigOptions: IConfigOptions;
    const Repository: ISignatureJobRequestsRepository
);
begin
  inherited Create;
  //  FSignatureRequestsFactory :=
  //     Utilities.CheckNotNullAndSet<Func<ISignatureRequests>>(SignatureRequestsFactory, 'SignatureRequestsFactory');
  FSignaturePDFFactory :=
      Utilities.CheckNotNullAndSet<Func<IPDFFileSignature>>(SignaturePDFFactory, 'SignaturePDFFactory');
  FConfigOptions := Utilities.CheckNotNullAndSet(ConfigOptions, 'ConfigOptions');
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
end;

function TSignatureSignerServiceRepository.New: IPDFFileSignature;
begin
  Result := FSignaturePDFFactory();
end;

procedure TSignatureSignerServiceRepository.Save(const PDFFile: IPDFFileSignature; const Req: ISignatureJobRequests);
var
  CertificateUsername: string;
  CertificatePassword: string;
  Payload: string;
  JsonObject: TJSONObject;
  DataObj: TJSONObject;
  IdValue: string;
  JsonStr: string;
  SignatureRequestsConcrete: ISignatureJobRequests;
begin

  //  CertificateUsername := Req.Firmatari.Username;
  //  CertificatePassword := Req.Firmatari.Password;

  Payload := TInputDocument.FileToBase64Payload(Req.sourcepath);

  try

    //    JsonStr :=
    //        FSignatureOpenAPIInsertCommandApi.Execute(
    //            TSignaturePDFDTO.Create(
    //                Payload,
    //                CertificateUsername,
    //                CertificatePassword,
    //                PDFFile.Title,
    //                PDFFile.Description,
    //                PDFFile.SignatureType,
    //                PDFFile.Callback
    //            )
    //        );
    //
    //    JsonObject := TJSONObject.ParseJSONValue(JsonStr) as TJSONObject;
    //    if not Assigned(JsonObject) then
    //      raise Exception.Create('JSON non valido');

    try
      DataObj := JsonObject.GetValue('data') as TJSONObject;
      if not Assigned(DataObj) then
        raise Exception.Create('Campo "data" non trovato');

      IdValue := DataObj.GetValue<string>('id');

      SignatureRequestsConcrete := Req;
      //      SignatureRequestsConcrete.SetExternalID(IdValue);
      //      SignatureRequestsConcrete.SetDateFirma(Now);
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
