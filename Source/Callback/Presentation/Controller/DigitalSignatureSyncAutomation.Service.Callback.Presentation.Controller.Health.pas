unit DigitalSignatureSyncAutomation.Service.Callback.Presentation.Controller.Health;

interface

uses
  Fido.Types,
  System.JSON,
  Spring,
  Fido.Http.Types,
  Fido.Api.Server.Resource.Attributes,
  Fido.Utilities,
  SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants;

type
  {$M+}
  [BaseUrl(Constants.API_PREFIX)]
  [Consumes(mtJson)]
  [Produces(mtJson)]
  THealthApiServerController = class(TObject)
  public
    [Path(rmGet, '/health')]
    function Default: TResult<string>;
  end;

implementation

function THealthApiServerController.Default: TResult<string>;
begin
  Result := TResult<string>.CreateSuccess('It Works!');
end;

end.
