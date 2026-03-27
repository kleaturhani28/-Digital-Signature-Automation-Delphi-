unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
  LoopPDFFileSignatureExecution;

interface

uses
  Spring.Collections,
  Fido.Utilities,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
    LoopPDFFileSignatureExecution.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.
    SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
    CallArchiveServiceApi.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
    DownloadSignedPDFFile.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
    ReachRunMaxLimit.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
    StartAsyncSignature.Intf;

type

  TLoopPDFFileSignatureExecutionUseCase = class(TInterfacedObject,
    ILoopPDFFileSignatureExecutionUseCase)
  private
    FRepository: ISignatureJobRequestsRepository;
    FStartAsyncSignatureUseCase: IStartAsyncSignatureUseCase;
    FDownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
    FCallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
    FReachRunMaxLimitUseCase: IReachRunMaxLimitUseCase;

  public
    procedure Run;

    constructor Create(const Repository: ISignatureJobRequestsRepository;
      const StartAsyncSignatureUseCase: IStartAsyncSignatureUseCase;
      const DownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
      const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
      const ReachRunMaxLimitUseCase: IReachRunMaxLimitUseCase);
  end;

implementation

{ TLoopPDFFileSignatureExecutionUseCase }

constructor TLoopPDFFileSignatureExecutionUseCase.Create(const Repository
  : ISignatureJobRequestsRepository;
  const StartAsyncSignatureUseCase: IStartAsyncSignatureUseCase;
  const DownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
  const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
  const ReachRunMaxLimitUseCase: IReachRunMaxLimitUseCase);
begin
  inherited Create;
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
  FStartAsyncSignatureUseCase := Utilities.CheckNotNullAndSet
    (StartAsyncSignatureUseCase, 'StartAsyncSignatureUseCase');
  FDownloadSignedPDFFileUseCase := Utilities.CheckNotNullAndSet
    (DownloadSignedPDFFileUseCase, 'DownloadSignedPDFFileUseCase');
  FCallArchiveServiceApiUseCase := Utilities.CheckNotNullAndSet
    (CallArchiveServiceApiUseCase, 'CallArchiveServiceApiUseCase');
  FReachRunMaxLimitUseCase := Utilities.CheckNotNullAndSet
    (ReachRunMaxLimitUseCase, 'ReachRunMaxLimitUseCase');
end;

procedure TLoopPDFFileSignatureExecutionUseCase.Run;
var
  List: IReadOnlyList<ISignatureJobRequests>;
  IsMaxLimitReached: Boolean;
begin
  List := FRepository.GetList;

  List.ForEach(
    procedure(const ISignatureJobRequests: ISignatureJobRequests)
    var
      ISignatureJobRequestsConcrete: ISignatureJobRequests;
    begin
      ISignatureJobRequestsConcrete := ISignatureJobRequests;

      IsMaxLimitReached := FReachRunMaxLimitUseCase.Run
        (ISignatureJobRequestsConcrete);

      if not IsMaxLimitReached then
      begin
        ISignatureJobRequestsConcrete.SetStato(1);
        ISignatureJobRequestsConcrete.SetDateFirma(Now);
        FRepository.Update(ISignatureJobRequestsConcrete);

        FStartAsyncSignatureUseCase.Run(ISignatureJobRequestsConcrete.ID);
      end;
    end);
end;

end.
