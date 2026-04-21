unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  Spring.Logging,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  Fido.Utilities,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf,
  Spring;

type
  TReachRunMaxLimitUseCase = class(TInterfacedObject, IReachRunMaxLimitUseCase)
  private
    FRepository: ISignatureJobRequestsRepository;
    FLogger: ILogger;

  public
    function Run(var Entity: ISignatureJobRequests): Boolean;

    constructor Create(const Logger: ILogger; const Repository: ISignatureJobRequestsRepository); reintroduce;
  end;

implementation

constructor TReachRunMaxLimitUseCase.Create(const Logger: ILogger; const Repository: ISignatureJobRequestsRepository);
begin
  inherited Create;
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
end;

function TReachRunMaxLimitUseCase.Run(var Entity: ISignatureJobRequests): Boolean;
var
  EntityLog: ISignatureJobRequestsLog;
begin
  Guard.CheckNotNull(Entity, 'SignatureRequests');

  Result := (Entity.max_attempts > 0) and (Entity.attempts >= Entity.max_attempts);

  //  if Result then
  //    Exit;
  //
  //  //  Entity.SetACTUAL_RUN(Entity.ACTUAL_RUN + 1);
  //  FRepository.Update(Entity);

end;

end.
