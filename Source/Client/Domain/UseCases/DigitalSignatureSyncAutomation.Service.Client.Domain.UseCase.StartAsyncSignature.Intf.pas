unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf;

interface

type

  IStartAsyncSignatureUseCase = interface(IInvokable)
    ['{B36256AB-31A5-4F4C-B66E-BC6072667DCF}']
    function Run(const JobId: Integer): Boolean;
  end;

implementation

end.
