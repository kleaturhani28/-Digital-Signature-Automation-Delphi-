unit DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.
  Signatories.Intf;

interface

uses
  SysUtils;

type

  TSignatories = record
  strict private
    FUsername: string;
    FPassword: string;
  public
    class operator Implicit(const Value: string): TSignatories;
    class operator Implicit(const Value: TSignatories): string;
    constructor Create(const AUsername, APassword: string);

    property Username: string read FUsername;
    property Password: string read FPassword;
  end;

implementation

{ TSignatories }

constructor TSignatories.Create(const AUsername, APassword: string);
begin
  if AUsername.IsEmpty or APassword.IsEmpty then
    raise EArgumentException.Create('Username or Password are empty');

  FUsername := AUsername.Trim;
  FPassword := APassword.Trim;
end;

class operator TSignatories.Implicit(const Value: string): TSignatories;
var
  CommaPos: Integer;
  U, P: string;
begin

  if Value.IsEmpty then
    raise Exception.Create('Signatories are empty in db.');

  CommaPos := Pos(',', Value);
  if CommaPos > 0 then
  begin
    U := Copy(Value, 1, CommaPos - 1).Trim;
    P := Copy(Value, CommaPos + 1, MaxInt).Trim;

    Result := TSignatories.Create(U, P);
  end
  else
    raise Exception.Create('Signatories Format not valid (missed ,).');
end;

class operator TSignatories.Implicit(const Value: TSignatories): string;
begin
  Result := Value.FUsername + ',' + Value.FPassword;
end;

end.
