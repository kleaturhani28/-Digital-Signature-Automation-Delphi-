unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution;

interface

uses
  Spring.Collections,
  Fido.Utilities,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  System.SysUtils;

type

  TLoopPDFFileSignatureExecutionUseCase = class(TInterfacedObject, ILoopPDFFileSignatureExecutionUseCase)
  private
    FRepository: ISignatureJobRequestsRepository;
    FStartAsyncSignatureUseCase: IStartAsyncSignatureUseCase;
    FDownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
    FCallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
    FReachRunMaxLimitUseCase: IReachRunMaxLimitUseCase;

  public
    procedure Run;

    constructor Create(
        const Repository: ISignatureJobRequestsRepository;
        const StartAsyncSignatureUseCase: IStartAsyncSignatureUseCase;
        const DownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
        const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
        const ReachRunMaxLimitUseCase: IReachRunMaxLimitUseCase
    );
  end;

implementation

{ TLoopPDFFileSignatureExecutionUseCase }

constructor TLoopPDFFileSignatureExecutionUseCase.Create(
    const Repository: ISignatureJobRequestsRepository;
    const StartAsyncSignatureUseCase: IStartAsyncSignatureUseCase;
    const DownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
    const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
    const ReachRunMaxLimitUseCase: IReachRunMaxLimitUseCase
);
begin
  inherited Create;
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
  FStartAsyncSignatureUseCase := Utilities.CheckNotNullAndSet(StartAsyncSignatureUseCase, 'StartAsyncSignatureUseCase');
  FDownloadSignedPDFFileUseCase :=
      Utilities.CheckNotNullAndSet(DownloadSignedPDFFileUseCase, 'DownloadSignedPDFFileUseCase');
  FCallArchiveServiceApiUseCase :=
      Utilities.CheckNotNullAndSet(CallArchiveServiceApiUseCase, 'CallArchiveServiceApiUseCase');
  FReachRunMaxLimitUseCase := Utilities.CheckNotNullAndSet(ReachRunMaxLimitUseCase, 'ReachRunMaxLimitUseCase');
end;

procedure TLoopPDFFileSignatureExecutionUseCase.Run;
var
  List: IReadOnlyList<ISignatureJobRequests>;
  IsMaxLimitReached: Boolean;
begin
  List := FRepository.GetList;

  List.ForEach(
      procedure(const SignatureRequests: ISignatureJobRequests)
      var
        SignatureRequestsConcrete: ISignatureJobRequests;
      begin
        SignatureRequestsConcrete := SignatureRequests;

        IsMaxLimitReached := FReachRunMaxLimitUseCase.Run(SignatureRequestsConcrete);

        if not IsMaxLimitReached then begin
          SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsProcessing);
          SignatureRequestsConcrete.Setsigned_at(Now);
          FRepository.Update(SignatureRequestsConcrete);

          FStartAsyncSignatureUseCase.Run(SignatureRequestsConcrete.ID);
        end;
      end
  );
end;

end.
