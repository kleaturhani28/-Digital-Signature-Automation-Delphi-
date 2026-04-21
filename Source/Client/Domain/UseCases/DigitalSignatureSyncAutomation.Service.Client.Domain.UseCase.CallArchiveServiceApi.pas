unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf;

type

  TCallArchiveServiceApiUseCase = class(TInterfacedObject, ICallArchiveServiceApiUseCase)

  public
    function Run(const SignedFilePath: string; const JobId: Integer): Boolean;
  end;

implementation

function TCallArchiveServiceApiUseCase.Run(const SignedFilePath: string; const
    JobId: Integer): Boolean;
begin
  // TODO -cMM: TCallArchiveServiceApiUseCase.Run default body inserted
end;

end.
