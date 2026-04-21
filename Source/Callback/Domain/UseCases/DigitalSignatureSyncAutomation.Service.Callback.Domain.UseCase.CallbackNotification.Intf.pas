unit DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.Intf;

interface

uses
  SysUtils;

type
  ECallbackNotificationExcpetion = class(Exception);

  ICallbackNotificationUseCase = interface(IInvokable)
    ['{69EC3D2B-889C-494E-A4EA-7C0820D2E1A2}']
    procedure Run(const DocumentId: string);
  end;

implementation

end.
