unit DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback;

interface

uses
  Spring,
  Spring.Collections,
  Fido.Utilities,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf;

type
  TCallbackEntity = class(TInterfacedObject, ICallbackEntity)
  private
    FUUID: string;
    Fcallbackurl: string;
  public
    function callbackurl: string;
    function UUID: string;

    procedure Setcallbackurl(const Value: string);
    procedure SetUUID(const Value: string);
  end;

implementation

function TCallbackEntity.callbackurl: string;
begin
  result := Fcallbackurl;
end;

procedure TCallbackEntity.Setcallbackurl(const Value: string);
begin
  Fcallbackurl := Value;
end;

procedure TCallbackEntity.SetUUID(const Value: string);
begin
  FUUID := Value;
end;

function TCallbackEntity.UUID: string;
begin
  result := FUUID;
end;

end.
