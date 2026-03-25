unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  Spring.Logging;

type
  TReachRunMaxLimitUseCase = class(TInterfacedObject, IReachRunMaxLimitUseCase)
  private
    FRepository: ISignatureJobRequestsRepository;
    FLogger: ILogger;

  public
    function Run(var Entity: ISignatureRequests): Boolean;

    constructor Create(
      const Logger: ILogger;
      const Repository: ISignatureRequestsRepository
      ); reintroduce;
  end;

implementation

constructor TReachRunMaxLimitUseCase.Create(
  const Logger: ILogger;
  const Repository: ISignatureRequestsRepository
  );
begin
  inherited Create;
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
end;

function TReachRunMaxLimitUseCase.Run(var Entity: ISignatureRequests): Boolean;
var
  EntityLog: ISignatureRequestsLog;
begin
  Guard.CheckNotNull(Entity, 'SignatureRequests');

  Result := (Entity.MAX_RUN <> 0) and (Entity.MAX_RUN = Entity.ACTUAL_RUN);

  if Result then
    Exit;

  Entity.SetACTUAL_RUN(Entity.ACTUAL_RUN + 1);
  FRepository.Update(Entity);

end;

end.
