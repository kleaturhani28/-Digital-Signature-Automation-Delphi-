unit DigitalSignatureSyncAutomation.Service.Client.Presentation.
  ViewModel.Main.Intf;

interface

uses
  Fido.DesignPatterns.Observable.Intf;

type
  IMainViewModel = interface(IObservable)
    ['{479E08AD-7A74-4A33-B617-2928E7DAB4DB}']
    procedure Welcome;
    function CommandResult: string;

    procedure SetCommand(const Value: string);
    function Command: string;

    function PrintUsage: string;
    procedure Clear;
    procedure Run;

  end;

implementation

end.
