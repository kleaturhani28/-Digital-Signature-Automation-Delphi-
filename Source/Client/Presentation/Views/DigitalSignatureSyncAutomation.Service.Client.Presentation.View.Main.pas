unit DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main;

interface

uses
  Fido.DesignPatterns.Observer.Intf,
  Fido.DesignPatterns.Observer.Notification.Intf,
  Fido.Utilities,
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main.Intf;

type
  TMainView = class(TInterfacedObject, IMainView, IObserver)
  private
    FViewModel: IMainViewModel;
    procedure InitGui;
  public
    procedure Show;
    procedure Notify(const Sender: IInterface; const Notification: INotification);
    constructor Create(const ViewModel: IMainViewModel); reintroduce;
    destructor Destroy; override;
  end;

implementation

constructor TMainView.Create(const ViewModel: IMainViewModel);
begin
  inherited Create;
  FViewModel := Utilities.CheckNotNullAndSet(ViewModel, 'ViewModel');
  FViewModel.RegisterObserver(Self);

  InitGui;
end;

destructor TMainView.Destroy;
begin
  FViewModel.UnregisterObserver(Self);
  inherited;
end;

procedure TMainView.InitGui;
begin

end;

procedure TMainView.Notify(const Sender: IInterface; const Notification: INotification);
begin
  //
end;

procedure TMainView.Show;
begin
  FViewModel.Clear;
  FViewModel.Welcome;
  Writeln('Run in progress...');
  FViewModel.Run;
end;

end.
