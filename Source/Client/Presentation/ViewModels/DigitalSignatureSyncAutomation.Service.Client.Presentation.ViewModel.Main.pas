unit DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main;

interface

uses
  Fido.DesignPatterns.Observable.Delegated,
  Fido.CommandLine.Intf,
  Fido.Utilities,
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution.Intf;

type
  TMainViewModel = class(TDelegatedObservable, IMainViewModel)
  private
    FCommandLine: IFidoCommandLine;
    FCommandResult: string;
    FCommand: string;
    FHelpOptions: IHelpOptions;
    FLoopPdfSignatureExecutionUseCase: ILoopPDFFileSignatureExecutionUseCase;
  public
    function Command: string;
    function CommandResult: string;
    procedure Run;
    function PrintUsage: string;
    procedure SetCommand(const Value: string);
    procedure SetCommandResult(const Value: string);
    procedure Welcome;
    procedure Clear;

    constructor Create(
        const CommandLine: IFidoCommandLine;
        const HelpOptions: IHelpOptions;
        const LoopPdfSignatureExecutionUseCase: ILoopPDFFileSignatureExecutionUseCase
    ); reintroduce;

  end;

implementation

function TMainViewModel.Command: string;
begin
  result := FCommand;
end;

function TMainViewModel.CommandResult: string;
begin
  result := FCommandResult;
end;

constructor TMainViewModel.Create(
    const CommandLine: IFidoCommandLine;
    const HelpOptions: IHelpOptions;
    const LoopPdfSignatureExecutionUseCase: ILoopPDFFileSignatureExecutionUseCase
);
begin
  inherited Create(nil);
  FCommandLine := Utilities.CheckNotNullAndSet(CommandLine, 'CommandLine');
  FHelpOptions := Utilities.CheckNotNullAndSet(HelpOptions, 'HelpOptions');
  FLoopPdfSignatureExecutionUseCase :=
      Utilities.CheckNotNullAndSet(LoopPdfSignatureExecutionUseCase, 'LoopPdfSignatureExecutionUseCase');
end;

procedure TMainViewModel.Clear;
begin
  FCommandResult := '';
  FCommand := '';
end;

function TMainViewModel.PrintUsage: string;
begin
  result := FCommandLine.PrintUsage(FHelpOptions.HelpCommand);
end;

procedure TMainViewModel.Run;
begin
  FLoopPdfSignatureExecutionUseCase.Run;
end;

procedure TMainViewModel.SetCommand(const Value: string);
begin
  FCommand := Value;
  Broadcast('Command');
end;

procedure TMainViewModel.SetCommandResult(const Value: string);
begin
  FCommandResult := Value;
  Broadcast('CommandResult');
end;

procedure TMainViewModel.Welcome;
begin
  SetCommandResult('OpenAPIDocSign');
  SetCommand(FCommandLine.Command);
end;

end.
