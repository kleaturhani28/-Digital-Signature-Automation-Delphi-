unit DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.
  SignatureJobRequests.Intf;

interface

uses
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf;

type

  ESignatureJobRequestsRepositoryException = class(Exception);

  ISignatureJobRequestsRepository = interface(IInvokable)
    ['{D60A7691-08F0-4BEB-B080-B7C91AF515CC}']

    procedure Save(const PDFFileSignature: IPDFFileSignature; const Req: ISignatureJobRequests);
    function New: IPDFFileSignature;
  end;

implementation

end.
