unit DigitalSignatureSyncAutomation.Service.Callback.Domain.Repository.CallbackRequest.Intf;

interface

uses
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf;

type
  ECallbackRequestRepository = class(Exception);

  ICallbackRequestRepository = interface(IInvokable)
    ['{7E467113-2ABD-4FC3-AC73-07FE21765B81}']
    function GetDocByID(const Value: string): ICallbackEntity;
  end;

implementation

end.
