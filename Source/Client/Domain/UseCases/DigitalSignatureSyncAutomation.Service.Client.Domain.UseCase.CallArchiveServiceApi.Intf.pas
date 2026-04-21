unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf;

interface

type

  ICallArchiveServiceApiUseCase = interface(IInvokable)
    ['{4B19ADF6-D7B6-4AC0-8509-ED461BB74AE5}']
    function Run(const SignedFilePath: string; const JobId: Integer): Boolean;
  end;

implementation

end.
