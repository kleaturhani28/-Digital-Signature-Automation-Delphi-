unit DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf;

interface

uses
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  Spring.Collections;

type

  ESignatureJobRequestsRepositoryException = class(Exception);

  ISignatureJobRequestsRepository = interface(IInvokable)
    ['{046F8B0C-416F-4961-8C12-D39D3E563438}']

    function GetList: IReadOnlyList<ISignatureJobRequests>;
    function GetPDFById(const Value: Integer): ISignatureJobRequests;
    function GetPDFByExternalId(const Value: string): ISignatureJobRequests;
    procedure Update(const Value: ISignatureJobRequests);
  end;

implementation

end.
