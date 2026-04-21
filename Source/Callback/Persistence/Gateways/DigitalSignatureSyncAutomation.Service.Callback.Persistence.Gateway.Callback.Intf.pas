unit DigitalSignatureSyncAutomation.Service.Callback.Persistence.Gateway.Callback.Intf;

interface

uses
  Fido.VirtualQuery.Intf,
  Spring.Collections,
  Spring,
  Fido.VirtualQuery.Attributes,
  Fido.VirtualStatement.Attributes,
  Fido.Virtual.Attributes,
  Fido.VirtualStatement.Intf;

type
  ICallbackEntityDTO = interface(IInvokable)
    ['{DDAD9722-E523-4FB7-BB5C-8D8ABF4ADABE}']
    function UUID: string;
    function callbackurl: string;
  end;

  [SQLResource('DIGITALSIGNATURESYNCAUTOMATION_SERVICE_CALLBACK_CALLBACKENTITYDOCBYIDQUERY')]
  ICallbackEntityDocByIDQuery = interface(IVirtualQuery)
    ['{5CFB4341-52C7-4FD1-B77D-F6B5BA0DCFDF}']
    function Open(const UUID: string): IReadOnlyList<ICallbackEntityDTO>;
  end;

implementation

end.
