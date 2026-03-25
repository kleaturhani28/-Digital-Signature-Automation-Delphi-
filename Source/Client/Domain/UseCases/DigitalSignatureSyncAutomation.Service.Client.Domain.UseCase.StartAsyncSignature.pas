unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
  StartAsyncSignature;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  Spring,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf;

type
  TStartAsyncSignatureUseCase = class(TInterfacedObject,
    IStartAsyncSignatureUseCase)
  private const
    RetryCount = 3;
  private
    FRepositoryJobLog: ISignatureJobRequestsLogRepository;
    FRepositoryAPI: ISignatureSignerServiceRepository;
    FRepositoryJobRequests: ISignatureJobRequestsRepository;
    FLogger: ILogger;
    FID_Richieste_Firma: Integer;
    FEntityLogFactory: Func<ISignatureJobRequestsLog>;
    FEntityFactory: Func<ISignaturePDF>;
    FEntityJobRequestFactory: Func<ISignatureJobRequests>;
    FRunOptions: IRunOptions;
  public
    function Run(const ID_Richieste_Firma: Integer): Boolean;

    constructor Create(const RepositoryJobLog
      : ISignatureJobRequestsLogRepository;
      const RepositoryAPI: ISignatureSignerServiceRepository;
      const RepositoryJobRequests: ISignatureJobRequestsRepository;
      const Logger: ILogger; const ID_Richieste_Firma: Integer;
      const EntityLogFactory: Func<ISignatureJobRequestsLog>;
      const EntityFactory: Func<ISignaturePDF>;
      const EntityJobRequestFactory: Func<ISignatureJobRequests>;
      const RunOptions: IRunOptions); reintroduce;
  end;

implementation

{ TStartAsyncSignatureUseCase }

constructor TStartAsyncSignatureUseCase.Create(const RepositoryJobLog
  : ISignatureJobRequestsLogRepository;
  const RepositoryAPI: ISignatureSignerServiceRepository;
  const RepositoryJobRequests: ISignatureJobRequestsRepository;
  const Logger: ILogger; const ID_Richieste_Firma: Integer;
  const EntityLogFactory: Func<ISignatureJobRequestsLog>;
  const EntityFactory: Func<ISignaturePDF>;
  const EntityJobRequestFactory: Func<ISignatureJobRequests>;
  const RunOptions: IRunOptions);
begin
  inherited Create;
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
  FRepositoryLog := Utilities.CheckNotNullAndSet(RepositoryLog,
    'RepositoryLog');
  FRepositoryAPI := Utilities.CheckNotNullAndSet(RepositoryAPI,
    'RepositoryAPI');
  FRepositoryJobRequests := Utilities.CheckNotNullAndSet(RepositoryJobRequests,
    'RepositoryJobRequests');
  FEntityLogFactory := Utilities.CheckNotNullAndSet<Func<ISignatureRequestsLog>>
    (EntityLogFactory, 'EntityLogFactory');
  FEntityFactory := Utilities.CheckNotNullAndSet<Func<ISignaturePDF>>
    (EntityFactory, 'EntityFactory');
  FEntityJobRequestFactory :=
    Utilities.CheckNotNullAndSet<Func<ISignatureJobRequests>>(EntityJobRequestFactory,
    'EntityJobRequestFactory');
  FRunOptions := Utilities.CheckNotNullAndSet(RunOptions, 'RunOptions');
end;

function TStartAsyncSignatureUseCase.Run(const ID_Richieste_Firma
  : Integer): Boolean;
var
  EntityLog: ISignatureJobRequestsLog;
  Entity: IPDFFileSignature;
  EntityRequest: ISignatureJobRequests;
  Response: THttpResponse;
  JsonStr: string;
  JsonObject, DataObj: TJSONObject;
  IdValue: string;
begin
  Result := False;

  FID_Richieste_Firma := ID_Richieste_Firma;

  EntityRequest := FRepositoryJobRequests.GetPDFById(FID_Richieste_Firma);
  Entity := FEntityFactory();
  try
    Result := Retries.Run<Boolean>(
      function: Boolean
      begin
        FRepositoryAPI.Save(Entity, EntityRequest);
        FLogger.Info('Simulated execution for ID_Richieste_Firma: %d',
          [ID_Richieste_Firma]);

        EntityLog := FRepositoryLog.New;
        EntityLog.SetERROR_CODE('OPENAPI OK');
        EntityLog.SetDATE_RUN(Now);
        EntityLog.SetID_Signature_Requests(ID_Richieste_Firma);
        FRepositoryLog.Store(EntityLog);

        Result := True;
      end,
      function(const E: Exception): Boolean
      begin
        Result := True;
        FLogger.Error('Attempt failed: %s', [E.Message]);

        EntityLog := FRepositoryLog.New;
        EntityLog.SetERROR_CODE('Attemp failed');
        EntityLog.SetERROR_MESSAGE(E.Message);
        EntityLog.SetDATE_RUN(Now);
        EntityLog.SetID_Signature_Requests(ID_Richieste_Firma);
        FRepositoryLog.Store(EntityLog);
      end, RetryCount, FRunOptions.RetryInterval);

  except
    on E: Exception do
    begin
      EntityLog := FRepositoryLog.New;
      EntityLog.SetERROR_CODE(Format('%d Attemps failed', [RetryCount]));
      EntityLog.SetERROR_MESSAGE('Retry next round...');
      EntityLog.SetDATE_RUN(Now);
      EntityLog.SetID_Signature_Requests(ID_Richieste_Firma);
      FRepositoryLog.Store(EntityLog);
    end;
  end;
end;

end.
