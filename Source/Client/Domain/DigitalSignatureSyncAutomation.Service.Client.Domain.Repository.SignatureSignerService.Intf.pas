unit DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf;

interface

uses
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf;

type
  ESignatureSignerServiceRepositoryException = class(Exception);

  ISignatureSignerServiceRepository = interface(IInvokable)
    ['{7499A556-08EB-4798-B146-B3B12394B3E8}']

    procedure Save(const PDFFile: IPDFFileDocumensoSignature; const Req: ISignatureJobRequests);
    function New: IPDFFileDocumensoSignature;
  end;

implementation

end.
