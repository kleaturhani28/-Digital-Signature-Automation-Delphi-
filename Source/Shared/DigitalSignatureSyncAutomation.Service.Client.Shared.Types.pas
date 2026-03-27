unit DigitalSignatureSyncAutomation.Service.Client.Shared.Types;

interface

uses
  System.Generics.Collections,
  System.Rtti,
  System.Classes,
  Spring.Collections,
  Fido.EventsDriven.Broker.PubSub.Intf,
  Fido.Memory.EventsDriven.Broker.PubSub,
  Fido.EventsDriven.Producer.Intf,
  Fido.Memory.EventsDriven.Producer.PubSub,
  Fido.EventsDriven.Consumer.PubSub.Intf,
  Fido.Memory.EventsDriven.Consumer.PubSub,
  Fido.EventsDriven.Listener.PubSub,
  Fido.EventsDriven.Publisher.Intf,
  Fido.EventsDriven.Publisher;

type
  PayloadType = TArray<TValue>;

  IPubSubEventsDrivenBroker = IPubSubEventsDrivenBroker<PayloadType>;
  TMemoryPubSubEventsDrivenBroker =
    TMemoryPubSubEventsDrivenBroker<PayloadType>;
  IPubSubEventsDrivenConsumer = IPubSubEventsDrivenConsumer<PayloadType>;
  TMemoryPubSubEventsDrivenConsumer =
    TMemoryPubSubEventsDrivenConsumer<PayloadType>;
  IPubSubEventsDrivenConsumerFactory =
    IPubSubEventsDrivenConsumerFactory<PayloadType>;
  IEventsDrivenProducer = IEventsDrivenProducer<PayloadType>;
  TMemoryPubSubEventsDrivenProducer =
    TMemoryPubSubEventsDrivenProducer<PayloadType>;
  IEventsDrivenProducerFactory = IEventsDrivenProducerFactory<PayloadType>;
  TPubSubEventsDrivenListener = TPubSubEventsDrivenListener<PayloadType>;
  IEventsDrivenPublisher = IEventsDrivenPublisher<PayloadType>;
  TEventsDrivenPublisher = TEventsDrivenPublisher<PayloadType>;

  TStringPair = record
  public
    Key: string;
    Value: string;
    constructor Create(const Key, Value: string);
  end;

implementation

constructor TStringPair.Create(const Key, Value: string);
begin
  Self.Key := Key;
  Self.Value := Value;
end;

end.
