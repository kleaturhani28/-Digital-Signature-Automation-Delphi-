unit DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf;

interface

type
  ICallbackEntity = interface(IInvokable)
    ['{E0BDA376-7AE9-4F90-AF49-97B52A931508}']
    function UUID: string;
    function callbackurl: string;

    procedure SetUUID(const Value: string);
    procedure Setcallbackurl(const Value: string);
  end;

implementation

end.
