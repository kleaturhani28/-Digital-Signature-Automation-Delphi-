unit DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Callback;

interface

uses
  System.JSON,
  System.SysUtils,
  Spring,
  Spring.Collections,
  Fido.Types,
  Fido.Http.Types,
  Fido.Api.Server.Resource.Attributes,
  Fido.Utilities,
  Threading,
  Web.HTTPApp,
  Classes,
  Fido.JSON.Marshalling,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback.Intf;

type
  {$M+}
  IData = interface(IInvokable)
    function uuid: string;
  end;

  ICallbackDto = interface(IInvokable)
    function data: IData;
  end;

  {$M+}
  [BaseUrl(Constants.API_PREFIX)]
  [Consumes(mtJson)]
  [Produces(mtJson)]
  TCallbackApiServerController = class(TObject)
  private
    FDownloadSignedPdfFileUseCase: IDownloadSignedPDFFileUseCase;
    FCallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase;
    FHandleSignatureCallbackUseCase: IHandleSignatureCallbackUseCase;

  public
    [Path(rmPost, 'callback/url')]
    procedure InsertCallbackPdfSignature(const [BodyParam] Callback: ICallbackDto);

    constructor Create(
        const DownloadSignedPdfFileUseCase: IDownloadSignedPDFFileUseCase;
        const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase
    );
  end;

implementation

uses
  Fido.Api.Server.Exceptions;

{ TCallbackApiServerController }

constructor TCallbackApiServerController.Create(
    const DownloadSignedPdfFileUseCase: IDownloadSignedPDFFileUseCase;
    const CallArchiveServiceApiUseCase: ICallArchiveServiceApiUseCase
);
begin
  inherited Create;
  FDownloadSignedPdfFileUseCase :=
      Utilities.CheckNotNullAndSet(DownloadSignedPdfFileUseCase, 'DownloadSignedPdfFileUseCase');
  FCallArchiveServiceApiUseCase :=
      Utilities.CheckNotNullAndSet(CallArchiveServiceApiUseCase, 'CallArchiveServiceApiUseCase');
end;

procedure TCallbackApiServerController.InsertCallbackPdfSignature(const Callback: ICallbackDto);
var
  SignatureId: string;
begin
  try
    SignatureId := Callback.data.uuid;

    FHandleSignatureCallbackUseCase.Run(SignatureId);
  except
    on E: Exception do
      raise EApiServer400.Create('Errore nella chiamata: ' + E.Message);
  end;
end;

end.
