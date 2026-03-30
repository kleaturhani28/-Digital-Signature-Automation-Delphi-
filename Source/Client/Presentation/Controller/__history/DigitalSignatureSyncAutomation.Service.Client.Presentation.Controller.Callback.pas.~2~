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
  Fido.JSON.Marshalling;

type
{$M+}
  IData = interface(IInvokable)
    function id: string;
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
    FDownloadSignedPdfUseCase: IDownloadSignedPdfUseCase;
    FCallAdiutoApiUseCase: ICallAdiutoApiUseCase;
    FHandleSignatureCallbackUseCase: IHandleSignatureCallbackUseCase;
  public
    [Path(rmPost, 'callback/url')]
    procedure InsertCallbackPdfSignature(const [BodyParam]Callback: ICallbackDto);

    constructor Create(
      const DownloadSignedPdfUseCase: IDownloadSignedPdfUseCase;
      const CallAdiutoApiUseCase: ICallAdiutoApiUseCase;
      const HandleSignatureCallbackUseCase: IHandleSignatureCallbackUseCase
      );
  end;

implementation

uses
  Fido.Api.Server.Exceptions;

{ TCallbackApiServerController }

constructor TCallbackApiServerController.Create(
  const DownloadSignedPdfUseCase: IDownloadSignedPdfUseCase;
  const CallAdiutoApiUseCase: ICallAdiutoApiUseCase;
  const HandleSignatureCallbackUseCase: IHandleSignatureCallbackUseCase
  );
begin
  inherited Create;
  FDownloadSignedPdfUseCase := Utilities.CheckNotNullAndSet(DownloadSignedPdfUseCase, 'DownloadSignedPdfUseCase');
  FCallAdiutoApiUseCase := Utilities.CheckNotNullAndSet(CallAdiutoApiUseCase, 'CallAdiutoApiUseCase');
  FHandleSignatureCallbackUseCase := Utilities.CheckNotNullAndSet(HandleSignatureCallbackUseCase, 'HandleSignatureCallbackUseCase');
end;

procedure TCallbackApiServerController.InsertCallbackPdfSignature(const Callback: ICallbackDto);
var
  SignatureId: string;
begin
  try
    SignatureId := Callback.data.id;

    FHandleSignatureCallbackUseCase.Run(SignatureId);
  except
    on E: Exception do
      raise EApiServer400.Create('Errore nella chiamata: ' + E.Message);
  end;
end;

end.
