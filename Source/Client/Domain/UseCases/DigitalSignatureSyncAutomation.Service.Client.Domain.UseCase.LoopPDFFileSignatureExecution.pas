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
begin
  List := FRepository.GetList;

  List.ForEach(
      procedure(const SignatureRequests: ISignatureJobRequests)
      var
        SignatureRequestsConcrete: ISignatureJobRequests;
        DownloadedFilePath: string;
        IsStartedSignature: Boolean;
        IsArchivedPdfFile: Boolean;
      begin
        SignatureRequestsConcrete := SignatureRequests;

        if FReachRunMaxLimitUseCase.Run(SignatureRequestsConcrete) then begin
          SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsFailed);
          SignatureRequestsConcrete.Setlast_error('Max attempts reached');
          FRepository.Update(SignatureRequestsConcrete);
          Exit;
        end;

        case SignatureRequestsConcrete.status of
          sjrsPending: begin
            SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsProcessing);
            FRepository.Update(SignatureRequestsConcrete);

            IsStartedSignature := FStartAsyncSignatureUseCase.Run(SignatureRequestsConcrete.id);

            if not IsStartedSignature then begin
              SignatureRequestsConcrete.Setattempts(SignatureRequestsConcrete.attempts + 1);

              if FReachRunMaxLimitUseCase.Run(SignatureRequestsConcrete) then
                SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsFailed)
              else
                SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsPending);

              SignatureRequestsConcrete.Setlast_error('Unable to start async signature');
              FRepository.Update(SignatureRequestsConcrete);
            end;

          end;

          sjrsProcessing: begin
            DownloadedFilePath := FDownloadSignedPDFFileUseCase.Run(SignatureRequestsConcrete.id);

            if DownloadedFilePath <> '' then begin
              IsArchivedPdfFile := FCallArchiveServiceApiUseCase.Run(DownloadedFilePath, SignatureRequestsConcrete.id);

              if IsArchivedPdfFile then begin
                SignatureRequestsConcrete.Setsigned_path(DownloadedFilePath);
                SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsSigned);
                SignatureRequestsConcrete.Setsigned_at(Now);
                SignatureRequestsConcrete.Setlast_error('');
                FRepository.Update(SignatureRequestsConcrete);
              end
              else begin
                SignatureRequestsConcrete.Setattempts(SignatureRequestsConcrete.attempts + 1);
                SignatureRequestsConcrete.Setlast_error('ArchiveService failed');

                if FReachRunMaxLimitUseCase.Run(SignatureRequestsConcrete) then
                  SignatureRequestsConcrete.Setstatus(TSignatureJobRequestsStatus.sjrsFailed);

                FRepository.Update(SignatureRequestsConcrete);
              end;

            end;
          end;
        end;
      end
  );
end;

end.
