unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
  ReachRunMaxLimit.Intf;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf;

type

  IReachRunMaxLimitUseCase = interface(IInvokable)
    ['{79E6ACDE-268E-464E-8926-547056CC8F61}']

    function Run(var Entity: ISignatureJobRequests): Boolean;
  end;

implementation

end.
