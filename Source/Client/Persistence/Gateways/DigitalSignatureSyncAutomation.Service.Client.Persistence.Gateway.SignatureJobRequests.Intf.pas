unit DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequests.Intf;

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
    function id: Integer;
    function sourcepath: string;
    function status: Integer;
    function attempts: integer;
    function max_attempts: integer;
    function external_id: string;
    function signed_path: string;
    function last_error: string;
    function created_at: TDateTime;
    function signed_at: TDateTime;
  end;

  [SQLResource('DIGITALSIGNATURESYNCAUTOMATION_SERVICE_CLIENT_SIGNATUREJOBREQUESTSLISTQUERY')]
  ISignatureJobRequestsListQuery = interface(IVirtualQuery)
    ['{157C23DD-86D8-44C8-981C-E1457A93B782}']
    function Open: IReadOnlyList<ISignatureJobRequestsDTO>;
  end;

  [SQLResource('DIGITALSIGNATURESYNCAUTOMATION_SERVICE_CLIENT_PDFBYIDQUERY')]
  IPDFByIdQuery = interface(IVirtualQuery)
    ['{4B7A0D8C-719A-4473-B7F8-0B865DBFAAF3}']
    function Open(const id: Integer): IReadOnlyList<ISignatureJobRequestsDTO>;
  end;

  [SQLResource('DIGITALSIGNATURESYNCAUTOMATION_CLIENT_PDFBYEXTERNALIDQUERY')]
  IPDFByExternalIdQuery = interface(IVirtualQuery)
    ['{E71F658E-5F49-49A4-A91E-1FD3A951AD33}']
    function Open(const external_id: string): IReadOnlyList<ISignatureJobRequestsDTO>;
  end;

  [Statement(TStatementType.stCommand, 'DIGITALSIGNATURESYNCAUTOMATION_CLIENT_SIGNATUREJOBREQUESTSUPDATECOMMAND')]
  ISignatureJobRequestsUpdateCommand = interface(IVirtualStatement)
    ['{E9B464A9-780B-4EE3-BBF4-784F886FE078}']
    function Execute(const id: Integer; const status: Integer; const signed_at: string): Integer;
  end;

implementation

end.
