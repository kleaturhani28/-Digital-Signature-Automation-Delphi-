unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  Spring,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf,
  Spring.Logging,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine,
  Fido.Utilities,
  Fido.Http.Response,
  JsonDataObjects,
  Fido.DesignPatterns.Retries,
  System.SysUtils;

type
  TStartAsyncSignatureUseCase = class(TInterfacedObject, IStartAsyncSignatureUseCase)
  private
    const
      RetryCount = 3;
  private
    FRepositoryJobLog: ISignatureJobRequestsLogRepository;
    FRepositoryAPI: ISignatureSignerServiceRepository;
    FRepositoryJobRequests: ISignatureJobRequestsRepository;
    FLogger: ILogger;
    FID_Richieste_Firma: Integer;
    FEntityLogFactory: Func<ISignatureJobRequestsLog>;
    FEntityFactory: Func<IPDFFileDocumensoSignature>;
    FEntityJobRequestFactory: Func<ISignatureJobRequests>;
    FRunOptions: IRunOptions;

  public
    function Run(const ID_Richieste_Firma: Integer): Boolean;

    constructor Create(
        const RepositoryJobLog: ISignatureJobRequestsLogRepository;
        const RepositoryAPI: ISignatureSignerServiceRepository;
        const RepositoryJobRequests: ISignatureJobRequestsRepository;
        const Logger: ILogger;
        const ID_Richieste_Firma: Integer;
        const EntityLogFactory: Func<ISignatureJobRequestsLog>;
        const EntityFactory: Func<IPDFFileDocumensoSignature>;
        const EntityJobRequestFactory: Func<ISignatureJobRequests>;
        const RunOptions: IRunOptions
    ); reintroduce;
  end;

implementation

{ TStartAsyncSignatureUseCase }

constructor TStartAsyncSignatureUseCase.Create(
    const RepositoryJobLog: ISignatureJobRequestsLogRepository;
    const RepositoryAPI: ISignatureSignerServiceRepository;
    const RepositoryJobRequests: ISignatureJobRequestsRepository;
    const Logger: ILogger;
    const ID_Richieste_Firma: Integer;
    const EntityLogFactory: Func<ISignatureJobRequestsLog>;
    const EntityFactory: Func<IPDFFileDocumensoSignature>;
    const EntityJobRequestFactory: Func<ISignatureJobRequests>;
    const RunOptions: IRunOptions
);
begin
  inherited Create;
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
  FRepositoryJobLog := Utilities.CheckNotNullAndSet(RepositoryJobLog, 'RepositoryJobLog');
  FRepositoryAPI := Utilities.CheckNotNullAndSet(RepositoryAPI, 'RepositoryAPI');
  FRepositoryJobRequests := Utilities.CheckNotNullAndSet(RepositoryJobRequests, 'RepositoryJobRequests');
  FEntityLogFactory :=
      Utilities.CheckNotNullAndSet<Func<ISignatureJobRequestsLog>>(EntityLogFactory, 'EntityLogFactory');
  FEntityFactory := Utilities.CheckNotNullAndSet<Func<IPDFFileDocumensoSignature>>(EntityFactory, 'EntityFactory');
  FEntityJobRequestFactory :=
      Utilities.CheckNotNullAndSet<Func<ISignatureJobRequests>>(EntityJobRequestFactory, 'EntityJobRequestFactory');
  FRunOptions := Utilities.CheckNotNullAndSet(RunOptions, 'RunOptions');
end;

function TStartAsyncSignatureUseCase.Run(const ID_Richieste_Firma: Integer): Boolean;
var
  EntityLog: ISignatureJobRequestsLog;
  Entity: IPDFFileDocumensoSignature;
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
    Result :=
        Retries.Run<Boolean>(
            function: Boolean
            begin
              FRepositoryAPI.Save(Entity, EntityRequest);
              FLogger.Info('Simulated execution for ID_Richieste_Firma: %d', [ID_Richieste_Firma]);

              EntityLog := FRepositoryJobLog.New;
              EntityLog.Setcode('OPENAPI OK');
              EntityLog.Setjob_id(ID_Richieste_Firma);
              FRepositoryJobLog.Store(EntityLog);

              Result := True;
            end,
            function(const E: Exception): Boolean
            begin
              Result := True;
              FLogger.Error('Attempt failed: %s', [E.Message]);

              EntityLog := FRepositoryJobLog.New;
              EntityLog.Setcode('Attemp failed');
              EntityLog.Setmessage(E.Message);
              EntityLog.Setjob_id(ID_Richieste_Firma);
              FRepositoryJobLog.Store(EntityLog);
            end,
            RetryCount,
            FRunOptions.RetryInterval
        );

  except
    on E: Exception do begin
      EntityLog := FRepositoryJobLog.New;
      EntityLog.Setcode(Format('%d Attemps failed', [RetryCount]));
      EntityLog.Setmessage('Retry next round...');
      EntityLog.Setjob_id(ID_Richieste_Firma);
      FRepositoryJobLog.Store(EntityLog);
    end;
  end;
end;

end.
