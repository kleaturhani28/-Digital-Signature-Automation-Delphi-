unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.
  SignatureJobRequests.Intf;

interface

uses
  Fido.VirtualQuery.Intf,
  Spring.Collections,
  Spring,
  Fido.VirtualQuery.Attributes,
  Fido.VirtualStatement.Attributes,
  Fido.Virtual.Attributes,
  Fido.VirtualStatement.Intf;

type

  ISignatureJobRequestsDTO = interface(IInvokable)
    ['{E855EACB-3F76-4D8F-9E80-5D11465AB88D}']
    function ID: Integer;
    function TipoApi: string;
    function Firmatari: string;
    function Stato: Integer;
    function FileInput: string;
    function DateIns: string;
    function DateFirma: string;
    function MAX_RUN: Integer;
    function ACTUAL_RUN: Integer;
    function ExternalID: string;
    function Family: string;
    function Fidd: string;
    function UpdateFields: string;
  end;

  [SQLResource('OPENAPIDOCSIGN_SERVICE_CLIENT_SIGNATUREREQUESTSLISTQUERY')]
  ISignatureRequestsListQuery = interface(IVirtualQuery)
    ['{4698CEE2-BEB3-4D9F-8828-7C7EA6449E6C}']
    function Open: IReadOnlyList<ISignatureJobRequestsDTO>;
  end;

  [SQLResource('OPENAPIDOCSIGN_SERVICE_CLIENT_PDFBYIDQUERY')]
  IPDFByIdQuery = interface(IVirtualQuery)
    ['{224EF893-F0D2-4AA3-AC54-D2A1CF56D640}']
    function Open(const ID: Integer): IReadOnlyList<ISignatureJobRequestsDTO>;
  end;

  [SQLResource('OPENAPIDOCSIGN_SERVICE_CLIENT_PDFBYEXTERNALIDQUERY')]
  IPDFByExternalIdQuery = interface(IVirtualQuery)
    ['{51CDF90B-A084-4B30-9782-95DDA73C9C27}']
    function Open(const ExternalID: string)
      : IReadOnlyList<ISignatureJobRequestsDTO>;
  end;

  [Statement(TStatementType.stCommand,
    'OPENAPIDOCSIGN_SERVICE_CLIENT_SIGNATUREREQUESTSUPDATECOMMAND')]
  ISignatureRequestsUpdateCommand = interface(IVirtualStatement)
    ['{A7AB6427-490C-490B-A934-C372A2234573}']
    function Execute(const ID: Integer; const Stato: Integer;
      const DateFirma: string; const ACTUAL_RUN: Integer;
      const ExternalID: string): Integer;
  end;

implementation

end.
