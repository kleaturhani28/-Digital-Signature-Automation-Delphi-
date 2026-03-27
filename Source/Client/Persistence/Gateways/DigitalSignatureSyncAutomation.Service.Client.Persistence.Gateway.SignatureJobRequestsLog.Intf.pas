unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequestsLog.Intf;

interface

uses
  Fido.VirtualStatement.Attributes,
  Fido.VirtualStatement.Intf,
  Spring.Collections,
  Fido.VirtualQuery.Attributes,
  Fido.VirtualQuery.Intf;

type

  [Statement(stScalarQuery, 'DIGITALSIGNATURESYNCAUTOMATION_SERVICE_CLIENT_SIGNATUREJOBREQUESTSLOGLASTIDQUERY')]
  ISignatureJobRequestsLogLastIdQuery = interface(IVirtualStatement)
    ['{0251BEA9-D941-4A1A-AA14-BC5210CC7B97}']
    function Open: Integer;
  end;

  [Statement(stCommand, 'DIGITALSIGNATURESYNCAUTOMATION_SERVICE_CLIENT_INSERTSIGNATUREJOBREQUESTSLOGCOMMAND')]
  IInsertSignatureJobRequestsLogCommand = interface(IVirtualStatement)
    ['{586BEC93-09B8-49AB-AD35-B5E0F987BCC9}']
    function Execute(
{$IFDEF SQLITE}
        const id: Integer;
{$ENDIF}
        const code: string;
        const &message: string;
        const level: string;
        const job_id: Integer
    ): Integer;
  end;

implementation

end.
