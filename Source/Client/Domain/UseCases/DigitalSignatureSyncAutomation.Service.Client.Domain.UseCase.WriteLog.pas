unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog;

interface

uses
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf,
  Fido.Utilities;

type
  TWriteLogUseCase = class(TInterfacedObject, IWriteLogUseCase)
  private
    FWriteLogRepository: ISignatureJobRequestsLogRepository;
  public
    procedure Run(const Value: ISignatureJobRequestsLog);

    constructor Create(const WriteLogRepository
      : ISignatureJobRequestsLogRepository);
  end;

implementation

constructor TWriteLogUseCase.Create(const WriteLogRepository
  : ISignatureJobRequestsLogRepository);
begin
  inherited Create;
  FWriteLogRepository :=
    Utilities.CheckNotNullAndSet<ISignatureJobRequestsLogRepository>
    (WriteLogRepository, 'WriteLogRepository');
end;

procedure TWriteLogUseCase.Run(const Value: ISignatureJobRequestsLog);
begin
  Utilities.CheckNotNullAndSet<ISignatureJobRequestsLog>(Value, 'Value');

  FWriteLogRepository.Store(Value);
end;

end.
