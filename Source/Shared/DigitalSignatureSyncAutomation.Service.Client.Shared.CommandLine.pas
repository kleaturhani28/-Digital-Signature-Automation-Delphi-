unit DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine;

interface

uses
  Fido.Immutable,
  IOUtils,
  System.DateUtils,
  SysUtils,
  Spring;

type
  IRunOptions = interface(IInvokable)
    ['{DCDDEADB-1A3A-4C14-A394-FB62FF18A91A}']
    function RetryInterval: Integer;
    procedure SetRetryInterval(const Value: Integer);
    function CallbackServer: Boolean;

    procedure SetCallbackServer(const Value: Boolean);
    function ProtocolReaderAddress: string;
    procedure SetProtocolReaderAddress(const Value: string);
  end;

  TRunOptions = class(TInterfacedObject, IRunOptions)
  private
    FRetryInterval: TImmutable<Integer>;
    FProtocolReaderAddress: TImmutable<string>;
    FCallbackServer: Boolean;
  public
    function RetryInterval: Integer;
    procedure SetRetryInterval(const Value: Integer);
    function CallbackServer: Boolean;

    procedure SetCallbackServer(const Value: Boolean);
    function ProtocolReaderAddress: string;
    procedure SetProtocolReaderAddress(const Value: string);
  end;

  IHelpOptions = interface(IInvokable)
    ['{93213D2A-424B-4E70-AB66-3E39922C3B58}']
    function HelpCommand: string;
    procedure SetHelpCommand(const Value: string);
  end;

  THelpOptions = class(TInterfacedObject, IHelpOptions)
  private
    FHelpCommand: TImmutable<string>;
  public
    function HelpCommand: string;
    procedure SetHelpCommand(const Value: string);
  end;

  IConfigOptions = interface(IInvokable)
    ['{1983111F-A96B-47FF-9F25-C31BC6B16137}']
    function IniFileName: string;
    function LogFileName: string;
    procedure SetIniFileName(const Value: string);
    procedure SetLogFileName(const Value: string);
  end;

  TConfigOptions = class(TInterfacedObject, IConfigOptions)
  private
    FIniFileName: TImmutable<string>;
    FLogFileName: TImmutable<string>;
  public
    function IniFileName: string;
    function LogFileName: string;
    procedure SetIniFileName(const Value: string);
    procedure SetLogFileName(const Value: string);
  end;

implementation

{ THelpOptions }

function THelpOptions.HelpCommand: string;
begin
  result := FHelpCommand;
end;

procedure THelpOptions.SetHelpCommand(const Value: string);
begin
  FHelpCommand := Value;
end;

function TConfigOptions.IniFileName: string;
begin
  if string(FIniFileName).Trim.IsEmpty then
    result := TPath.ChangeExtension(TPath.Combine(TPath.GetLibraryPath,
      TPath.GetFileName(ParamStr(0))), '.ini')
  else
    result := FIniFileName;
end;

function TConfigOptions.LogFileName: string;
begin
  if string(FLogFileName).Trim.IsEmpty then
    result := TPath.ChangeExtension(TPath.Combine(TPath.GetLibraryPath,
      TPath.GetFileName(ParamStr(0))), '.log')
  else
    result := FLogFileName;
end;

procedure TConfigOptions.SetIniFileName(const Value: string);
begin
  FIniFileName := Value;
end;

procedure TConfigOptions.SetLogFileName(const Value: string);
begin
  FLogFileName := Value;
end;

{ TRunOptions }

procedure TRunOptions.SetCallbackServer(const Value: Boolean);
begin
  FCallbackServer := Value;
end;

function TRunOptions.CallbackServer: Boolean;
begin
  result := FCallbackServer;
end;

function TRunOptions.ProtocolReaderAddress: string;
var
  pa: string;
begin
  pa := FProtocolReaderAddress;
  if pa.Trim.IsEmpty then
    result := 'esignature.openapi.com'
  else
    result := FProtocolReaderAddress;

end;

function TRunOptions.RetryInterval: Integer;
begin
  if Integer(FRetryInterval) <= 0 then
    result := 1000
  else
    result := Integer(FRetryInterval) * 1000;
end;

procedure TRunOptions.SetProtocolReaderAddress(const Value: string);
begin
  FProtocolReaderAddress := Value;
end;

procedure TRunOptions.SetRetryInterval(const Value: Integer);
begin
  FRetryInterval := Value;
end;

end.
