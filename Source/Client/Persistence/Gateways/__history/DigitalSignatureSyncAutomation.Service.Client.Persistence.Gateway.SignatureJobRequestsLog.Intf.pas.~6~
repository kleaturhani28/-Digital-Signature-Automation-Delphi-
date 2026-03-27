unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.
  SignatureJobRequestsLog.Intf;

interface

uses
  Fido.VirtualStatement.Attributes,
  Fido.VirtualStatement.Intf,
  Spring.Collections,
  Fido.VirtualQuery.Attributes,
  Fido.VirtualQuery.Intf;

type

  [Statement(stScalarQuery,
    'OPENAPIDOCSIGN_SERVICE_CLIENT_SIGNATUREREQUESTSLOGLASTIDQUERY')]
  ISignatureRequestsLogLastIdQuery = interface(IVirtualStatement)
    ['{C8EA99CD-DF08-458B-B1AD-485798BD987E}']
    function Open: Integer;
  end;

  [Statement(stCommand,
    'OPENAPIDOCSIGN_SERVICE_CLIEN_INSERTSIGNATUREREQUESTSLOGCOMMAND')]
  IInsertSignatureRequestsLogCommand = interface(IVirtualStatement)
    ['{1BC25FD5-7332-4E85-8D3C-0DF664C4C6F4}']
    function Execute(
{$IFDEF SQLITE}
      const ID: Integer;
{$ENDIF}
      const ERROR_CODE: string; const ERROR_MESSAGE: string;
      const DATE_RUN: string; const ID_Signature_Requests: Integer): Integer;
  end;

implementation

end.
