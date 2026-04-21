unit DigitalSignatureSyncAutomation.Service.Callback.Presentation.Consumer.IDReady;

interface

uses
  Spring.Logging,
  Fido.Utilities,
  System.SysUtils,
  System.Rtti,
  Spring,
  Spring.Collections,
  Fido.Functional,
  Fido.Functional.Tries,
  Fido.Mappers,
  Fido.Logging.Utils,
  Fido.JSON.Marshalling,
  Fido.EventsDriven.Attributes,
  Fido.EventsDriven.Publisher.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants;

type

  IVariableDTO = interface(IInvokable)
    ['{DA105122-60DF-4328-BE57-16E564F12DB9}']
    function UUID: string;
    function Callbackurl: string;
  end;

  TCallbackVariableIDReadyConsumer = class
  private
    FCallbackNotificationUseCase: ICallbackNotificationUseCase;
    FLogger: ILogger;
  public
    [TriggeredByEvent(Constants.SubscriberTriggerParameters.Channel, Constants.SubscriberTriggerParameters.EventName)]
    procedure Run(const Payload: string);

    constructor Create(const Logger: ILogger; const CallbackNotificationUseCase: ICallbackNotificationUseCase);
  end;

implementation

{ TCallbackVariableIDReadyConsumer }

constructor TCallbackVariableIDReadyConsumer.Create(
    const Logger: ILogger;
    const CallbackNotificationUseCase: ICallbackNotificationUseCase
);
begin
  inherited Create;
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
  FCallbackNotificationUseCase :=
      Utilities.CheckNotNullAndSet(CallbackNotificationUseCase, 'CallbackNotificationUseCase');
end;

procedure TCallbackVariableIDReadyConsumer.Run(const Payload: string);
begin
  FLogger.Debug('%s: Consumer received message with payload "%s"', [Self.ClassName, Payload]);
  FCallbackNotificationUseCase.Run(Payload);
end;

end.
