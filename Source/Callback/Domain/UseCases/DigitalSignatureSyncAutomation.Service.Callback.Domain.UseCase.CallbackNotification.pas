unit DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification;

interface

uses
  Spring,
  Fido.Utilities,
  Spring.Logging,
  Fido.Functional.Retries,
  Fido.DesignPatterns.Retries,
  SysUtils,
  System.Net.HttpClient,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Repository.CallbackRequest.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf;

type

  TCallbackNotificationUseCase = class(TInterfacedObject, ICallbackNotificationUseCase)
  private
    const
      RetryConnect = 3;
      RetryInterval = 500;
  private
    FCallbackRequestRepository: ICallbackRequestRepository;
    FLogger: ILogger;

  public
    procedure Run(const DocumentId: string);

    constructor Create(const CallbackRequestRepository: ICallbackRequestRepository; const Logger: ILogger);
  end;

implementation

constructor TCallbackNotificationUseCase.Create(
    const CallbackRequestRepository: ICallbackRequestRepository;
    const Logger: ILogger
);
begin
  FCallbackRequestRepository := Utilities.CheckNotNullAndSet(CallbackRequestRepository, 'CallbackRequestRepository');
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
end;

procedure TCallbackNotificationUseCase.Run(const DocumentId: string);
var
  Entity: ICallbackEntity;
  CallbackResponse: IHttpResponse;
  WebServer: IShared<THTTPClient>;
  URL: string;
begin
  Entity := FCallbackRequestRepository.GetDocByID(DocumentId);
  URL := Entity.callbackurl;

  WebServer := Shared.Make(THTTPClient.Create);
  WebServer.SecureProtocols :=
      [
          THTTPSecureProtocol.SSL2,
          THTTPSecureProtocol.SSL3,
          THTTPSecureProtocol.TLS1,
          THTTPSecureProtocol.TLS11,
          THTTPSecureProtocol.TLS12,
          THTTPSecureProtocol.TLS13
      ];

  try
    Retries.Run(
        procedure
        begin
          CallbackResponse := WebServer.Get(URL);
          if CallbackResponse.StatusCode <> 200 then
            raise ECallbackNotificationExcpetion.CreateFmt(
                'HTTP Error: %d - %s (Content: %s)',
                [CallbackResponse.StatusCode, CallbackResponse.StatusText, CallbackResponse.ContentAsString]);
        end,
        function(const E: Exception): Boolean
        begin
          FLogger.Warn('Error calling callback "%s" and retry', [Entity.callbackurl], E);
          result := True;
        end,
        RetryConnect,
        RetryInterval
    );

  except
    on E: Exception do begin
      FLogger.Error('Final error calling callback for ID %s: %s', [DocumentId, E.Message]);
      raise;
    end;
  end;

end;

end.
