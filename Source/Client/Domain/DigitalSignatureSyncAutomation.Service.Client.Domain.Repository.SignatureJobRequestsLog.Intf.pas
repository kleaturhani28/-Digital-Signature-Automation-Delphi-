unit DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.
  SignatureJobRequestsLog.Intf;

interface

uses
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf;

type

  ESignatureJobRequestsLogRepositoryException = class(Exception);

  ISignatureJobRequestsLogRepository = interface(IInvokable)
    ['{06FB2636-0DCA-4E83-B907-38FA49C94548}']

    function Store(const Value: ISignatureJobRequestsLog): ISignatureJobRequestsLog;
    function New: ISignatureJobRequestsLog;
  end;

implementation

end.
