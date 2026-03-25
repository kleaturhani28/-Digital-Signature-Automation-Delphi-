unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog.Intf;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf;

type
  IWriteLogUseCase = interface(IInvokable)
    ['{AA985580-1A81-4D8C-9E80-5350F8EA7768}']
    procedure Run(const Value: ISignatureJobRequestsLog);
  end;

implementation

end.
