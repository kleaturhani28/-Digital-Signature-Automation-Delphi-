unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback;

interface

uses
  Fido.Utilities,
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  System.Classes;

type
  THandleSignatureCallbackUseCase = class(TInterfacedObject, IHandleSignatureCallbackUseCase)
  private
    FDownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
    FCallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
    FRepository: ISignatureJobRequestsRepository;
  public
    procedure Run(const SignatureId: string);

    constructor Create(
        const DownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
        const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
        const Repository: ISignatureJobRequestsRepository
    );
  end;

implementation

constructor THandleSignatureCallbackUseCase.Create(
    const DownloadSignedPDFFileUseCase: IDownloadSignedPDFFileUseCase;
    const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
    const Repository: ISignatureJobRequestsRepository
);
begin
  inherited Create;
  FDownloadSignedPDFFileUseCase :=
      Utilities.CheckNotNullAndSet(DownloadSignedPDFFileUseCase, 'DownloadSignedPDFFileUseCase');
  FCallArchiveServiceApiUseCase :=
      Utilities.CheckNotNullAndSet(CallArchiveServiceApiUseCase, 'CallArchiveServiceApiUseCase');
  FRepository := Utilities.CheckNotNullAndSet(Repository, 'Repository');
end;

procedure THandleSignatureCallbackUseCase.Run(const SignatureId: string);
var
  SignatureJobRequest: ISignatureJobRequests;
begin
  FDownloadSignedPDFFileUseCase.Run(SignatureId.ToInteger);

  SignatureJobRequest := FRepository.GetPDFByExternalId(SignatureId);

  FCallArchiveServiceApiUseCase.Run(SignatureJobRequest.sourcepath, SignatureId.toInteger);

  SignatureJobRequest.Setstatus(TSignatureJobRequestsStatus.sjrsSigned);
  FRepository.Update(SignatureJobRequest);
end;

end.
