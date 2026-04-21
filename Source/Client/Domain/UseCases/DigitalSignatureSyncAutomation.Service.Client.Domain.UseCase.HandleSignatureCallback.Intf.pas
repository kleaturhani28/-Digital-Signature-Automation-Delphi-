unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback.Intf;

interface

uses
  SysUtils;

type
  EHandleSignatureCallbackException = class(Exception);

  IHandleSignatureCallbackUseCase = interface(IInvokable)
    ['{7E8F6AF8-1EAD-4E90-9121-023FC650F1C9}']

    procedure Run(const SignatureId: string);
  end;

implementation

end.
