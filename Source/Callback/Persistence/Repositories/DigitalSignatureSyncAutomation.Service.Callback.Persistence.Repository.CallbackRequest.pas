unit DigitalSignatureSyncAutomation.Service.Callback.Persistence.Repository.CallbackRequest;

interface

uses
  Spring,
  Spring.Collections,
  Fido.Utilities,
  Fido.Mappers,
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Repository.CallbackRequest.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Persistence.Gateway.Callback.Intf;

type

  TCallbackRequestRepository = class(TInterfacedObject, ICallbackRequestRepository)
  private
    FCallbackEntityFactory: Func<ICallbackEntity>;
    FCallbackEntityDocByIDQuery: ICallbackEntityDocByIDQuery;

  public
    function GetDocByID(const Value: string): ICallbackEntity;

    constructor Create(
        const CallbackEntityFactory: Func<ICallbackEntity>;
        const CallbackEntityDocByIDQuery: ICallbackEntityDocByIDQuery
    );

  end;

implementation

constructor TCallbackRequestRepository.Create(
    const CallbackEntityFactory: Func<ICallbackEntity>;
    const CallbackEntityDocByIDQuery: ICallbackEntityDocByIDQuery
);
begin
  inherited Create;
  FCallbackEntityFactory :=
      Utilities.CheckNotNullAndSet<Func<ICallbackEntity>>(CallbackEntityFactory, 'CallbackEntityFactory');
  FCallbackEntityDocByIDQuery := Utilities.CheckNotNullAndSet(CallbackEntityDocByIDQuery, 'CallbackEntityDocByIDQuery');
end;

function TCallbackRequestRepository.GetDocByID(const Value: string): ICallbackEntity;
var
  Items: IReadOnlyList<ICallbackEntityDTO>;
begin
  Result := nil;
  try
    Items := FCallbackEntityDocByIDQuery.Open(Value);

    if Items.Count <> 1 then
      raise ECallbackRequestRepository.CreateFmt('%d Doc found for id #%d.', [Items.Count, Value]);

    Result := FCallbackEntityFactory();
    Mappers.Map(Items[0], Result);
  except
    on E: Exception do
      raise ECallbackRequestRepository.CreateFmt('Doc #%d not found for this error: %s', [Value, E.Message]);
  end;

end;

initialization

  Mappers.RegisterMapper<ICallbackEntityDTO, ICallbackEntity>(
      procedure(const Source: ICallbackEntityDTO; var Destination: ICallbackEntity)
      var
        LocalDoc: ICallbackEntity;
      begin
        Destination.SetUUID(Source.UUID);
        Destination.Setcallbackurl(Source.callbackurl);
      end
  );

end.
