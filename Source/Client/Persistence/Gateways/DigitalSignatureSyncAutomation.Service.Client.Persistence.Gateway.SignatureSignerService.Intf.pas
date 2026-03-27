unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureSignerService.Intf;

interface

uses
  Fido.Api.Client.VirtualApi.Intf,
  Fido.Api.Client.VirtualApi.Attributes,
  Fido.Api.Client.VirtualApi.Call,
  Fido.Api.Client.VirtualApi.Configuration.Intf,
  Fido.Api.Client.VirtualApi.Configuration,
  Fido.Http.Types,
  Classes,
  Spring,
  Spring.Collections,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Utils;

type
  Icallback = interface(IInvokable)
    ['{268B5A43-7694-4508-A06D-5C62A3F8161F}']
    function url: string;
  end;

  Tcallback = class(TInterfacedObject, Icallback)
  private
    Furl: string;
  public
    function url: string;

    constructor Create(const Aurl: string);
  end;

  TSignaturePDFDTO = record
  private
    FinputDocuments: string;
    FcertificateUsername: string;
    FcertificatePassword: string;
    Ftitle: string;
    Fdescription: string;
    FsignatureType: string;
    Fcallback: Icallback;

  public
    function certificateUsername: string;
    function certificatePassword: string;
    function title: string;
    function description: string;
    function signatureType: string;
    function inputDocuments: string;
    function callback: Icallback;

    constructor Create(
        inputDocuments: string;
        certificateUsername: string;
        certificatePassword: string;
        title: string;
        description: string;
        signatureType: string;
        callback: Icallback
    );
  end;

  ISignatureOpenAPIInsertApiConfiguration = interface(IClientVirtualApiConfiguration)
    ['{6971B8DD-CE9C-44CC-A6A9-3134AE8065E5}']
  end;

  TSignatureOpenAPIInsertApiConfiguration =
      class(TActiveVirtualApiConfiguration, ISignatureOpenAPIInsertApiConfiguration)
  public
    procedure CallBegins(const Call: TClientVirtualApiCall); override;
  end;

  ISignatureOpenAPIInsertCommandApi = interface(IClientVirtualApi)
    ['{23ABE63C-924A-4038-8CB4-700BFF9BC265}']
    [Endpoint(rmPOST, '/EU-QES_automatic')]
    [RequestParam('PDFDetails')]
    function Execute(const PDFDetails: TSignaturePDFDTO): string;
  end;

implementation

{ TSignatureOpenAPIInsertApiConfiguration }

procedure TSignatureOpenAPIInsertApiConfiguration.CallBegins(const Call: TClientVirtualApiCall);
var
  Token: string;
begin
  inherited;
  Utils.Authorization.InitCall(Call);
end;

{ TSignaturePDFDTO }

constructor TSignaturePDFDTO.Create(
    inputDocuments: string;
    certificateUsername: string;
    certificatePassword: string;
    title: string;
    description: string;
    signatureType: string;
    callback: Icallback
);
begin
  FinputDocuments := inputDocuments;
  FcertificateUsername := certificateUsername;
  FcertificatePassword := certificatePassword;
  Ftitle := title;
  Fdescription := description;
  FsignatureType := signatureType;
  Fcallback := callback;

end;

function TSignaturePDFDTO.callback: Icallback;
begin
  result := Fcallback;
end;

function TSignaturePDFDTO.certificatePassword: string;
begin
  result := FcertificatePassword;
end;

function TSignaturePDFDTO.certificateUsername: string;
begin
  result := FcertificateUsername;
end;

function TSignaturePDFDTO.description: string;
begin
  result := Fdescription;
end;

function TSignaturePDFDTO.inputDocuments: string;
begin
  result := FinputDocuments;
end;

function TSignaturePDFDTO.signatureType: string;
begin
  result := FsignatureType;
end;

function TSignaturePDFDTO.title: string;
begin
  result := Ftitle;
end;

{ Tcallback }

constructor Tcallback.Create(const Aurl: string);
begin
  inherited Create;
  Furl := Aurl;
end;

function Tcallback.url: string;
begin
  result := Furl;
end;

end.
