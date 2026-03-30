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
  DigitalSignatureSyncAutomation.Service.Client.Shared.Utils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf;

type
  {
  DA VEDERE DOPO..

  Icallback = interface(IInvokable)
  //GUID
    function url: string;
  end;

  Tcallback = class(TInterfacedObject, Icallback)
  private
    Furl: string;
  public
    function url: string;

    constructor Create(const Aurl: string);
  end;
 }

  TEnvelopeDistributeApi = record
  private
    FenvelopeId: string;

  public
    function envelopeId: string;
    constructor Create(const envelopeId: string);
  end;

  IRecipientApi = interface(IInvokable)
    function email: string;
    function name: string;
    function role: TSignRecipientRoles;
  end;

  TRecipientApi = class(TInterfacedObject, IRecipientApi)
  private
    Femail: string;
    Fname: string;
    Frole: TSignRecipientRoles;

  public
    function email: string;
    function name: string;
    function role: TSignRecipientRoles;

    constructor Create(Aemail: string; Aname: string; Arole: TSignRecipientRoles);
  end;

  TSignatureEnvelopeDTO = record
  private
    Ftype: string;
    Ftitle: string;
    Frecipients: IList<IRecipientApi>;
  // Fcallback: Icallback;

  public
    function &type: string;
    function title: string;
    function recipients: IReadOnlyList<IRecipientApi>;

    // function callback: Icallback;

    constructor Create(const &type: string; const title: string; const recipients: IReadOnlyList<IRecipientApi>);
  end;

  // Step 1: Create envelope with recipients and fields
  ICreateSignatureDocumensoSiteDevelopersInsertApiConfiguration = interface(IClientVirtualApiConfiguration)
    ['{17987D12-5BFC-4D70-97F2-1849260FF0EC}']
  end;

  TCreateSignatureDocumensoSiteDevelopersInsertApiConfiguration =
      class(TActiveVirtualApiConfiguration, ICreateSignatureDocumensoSiteDevelopersInsertApiConfiguration)
  public
    procedure CallBegins(const Call: TClientVirtualApiCall); override;
  end;

  ICreateSignatureDocumensoSiteDevelopersInsertCommandApi = interface(IClientVirtualApi)
    ['{5D4CD0E2-6846-47BF-AFBB-321BE330455B}']
    [Endpoint(rmPOST, '/envelope/create')]
    [RequestParam('Details')]
    function Execute(const Details: TSignatureEnvelopeDTO): string;
  end;

  // Step 2: Distribute (send) the document
  ISendSignatureDocumensoSiteDevelopersInsertApiConfiguration = interface(IClientVirtualApiConfiguration)
    ['{7050449D-DC60-4793-992E-F4A0607B638D}']
  end;

  TSendSignatureDocumensoSiteDevelopersInsertApiConfiguration =
      class(TActiveVirtualApiConfiguration, ISendSignatureDocumensoSiteDevelopersInsertApiConfiguration)
  public
    procedure CallBegins(const Call: TClientVirtualApiCall); override;
  end;

  ISendSignatureDocumensoSiteDevelopersInsertCommandApi = interface(IClientVirtualApi)
    ['{3039E493-2D12-4E40-A39B-89BE44FB651C}']
    [Endpoint(rmPOST, '/envelope/distribute')]
    [RequestParam('Details')]
    function Execute(const Details: TEnvelopeDistributeApi): string;
  end;

implementation

{ TCreateSignatureDocumensoSiteDevelopersInsertApiConfiguration }

procedure TCreateSignatureDocumensoSiteDevelopersInsertApiConfiguration.CallBegins(const Call: TClientVirtualApiCall);
var
  Token: string;
begin
  inherited;
  Utils.Authorization.InitCall(Call);
end;

constructor TRecipientApi.Create(Aemail, Aname: string; Arole: TSignRecipientRoles);
begin
  inherited Create;
  Femail := Aemail;
  Fname := Aname;
  Frole := Arole;
end;

// { Tcallback }
//
// constructor Tcallback.Create(const Aurl: string);
// begin
//  inherited Create;
//  Furl := Aurl;
// end;
//
// function Tcallback.url: string;
// begin
//  result := Furl;
// end;

function TRecipientApi.email: string;
begin
  result := Femail;
end;

function TRecipientApi.name: string;
begin
  result := Fname;
end;

function TRecipientApi.role: TSignRecipientRoles;
begin
  result := FRole;
end;

constructor TEnvelopeDistributeApi.Create(const envelopeId: string);
begin
  FenvelopeId := envelopeId;
end;

function TEnvelopeDistributeApi.envelopeId: string;
begin
  result := FenvelopeId;
end;

{ TSignatureEnvelopeDTO }

constructor TSignatureEnvelopeDTO.Create(const &type, title: string; const recipients: IReadOnlyList<IRecipientApi>);
begin
  Ftype := &type;
  Ftitle := title;
  FRecipients := TCollections.CreateList<IRecipientApi>(recipients);
end;

function TSignatureEnvelopeDTO.recipients: IReadOnlyList<IRecipientApi>;
begin
  result := FRecipients.AsReadOnly;
end;

function TSignatureEnvelopeDTO.title: string;
begin
  result := FTitle;
end;

function TSignatureEnvelopeDTO.&type: string;
begin
  result := Ftype;
end;

{ TSendSignatureDocumensoSiteDevelopersInsertApiConfiguration }

procedure TSendSignatureDocumensoSiteDevelopersInsertApiConfiguration.CallBegins(const Call: TClientVirtualApiCall);
begin
  inherited;
  Utils.Authorization.InitCall(Call);
end;

end.
