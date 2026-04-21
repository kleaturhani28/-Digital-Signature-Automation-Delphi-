unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.Signatories.Intf;

type

  TSignatureJobRequests = class(TInterfacedObject, ISignatureJobRequests)
  private
    Fattemps: Integer;
    Fcreated_at: TDateTime;
    Fid: Integer;
    Flast_error: string;
    Fmax_attempts: Integer;
    Fexternal_id: string;
    Fsigned_at: TDateTime;
    Fsigned_path: string;
    Fsourcepath: string;
    Fstatus: TSignatureJobRequestsStatus;

  public
    function attempts: integer;
    function created_at: TDateTime;
    function id: Integer;
    function last_error: string;
    function max_attempts: integer;
    function signed_at: TDateTime;
    function signed_path: string;
    function sourcepath: string;
    function status: TSignatureJobRequestsStatus;
    function external_id: string;

    procedure Setexternal_id(const Value: string);
    procedure Setattempts(const Value: Integer);
    procedure Setcreated_at(const Value: TDateTime);
    procedure Setid(const Value: Integer);
    procedure Setlast_error(const Value: string);
    procedure Setmax_attempts(const Value: integer);
    procedure Setsigned_at(const Value: TDateTime);
    procedure Setsigned_path(const Value: string);
    procedure Setsourcepath(const Value: string);
    procedure Setstatus(const Value: TSignatureJobRequestsStatus);

    constructor Create;

  end;

implementation

{ TSignatureJobRequests }

constructor TSignatureJobRequests.Create;
begin
  inherited Create;

  Fattemps := 0;
  Fcreated_at := Now;
  Fid := -1;
  Fmax_attempts := 0;
  Fsigned_at := 0;;
  Fstatus := TSignatureJobRequestsStatus.sjrsPending;
end;

function TSignatureJobRequests.attempts: integer;
begin
  result := Fattemps;
end;

function TSignatureJobRequests.created_at: TDateTime;
begin
  result := Fcreated_at;
end;

function TSignatureJobRequests.external_id: string;
begin
  result := Fexternal_id;
end;

function TSignatureJobRequests.id: Integer;
begin
  result := Fid;
end;

function TSignatureJobRequests.last_error: string;
begin
  result := Flast_error;
end;

function TSignatureJobRequests.max_attempts: integer;
begin
  result := Fmax_attempts;
end;

procedure TSignatureJobRequests.Setattempts(const Value: Integer);
begin
  Fmax_attempts := Value;
end;

procedure TSignatureJobRequests.Setcreated_at(const Value: TDateTime);
begin
  Fcreated_at := Value;
end;

procedure TSignatureJobRequests.Setexternal_id(const Value: string);
begin
  Fexternal_id := Value;
end;

procedure TSignatureJobRequests.Setid(const Value: Integer);
begin
  Fid := Value;
end;

procedure TSignatureJobRequests.Setlast_error(const Value: string);
begin
  Flast_error := Value;
end;

procedure TSignatureJobRequests.Setmax_attempts(const Value: integer);
begin
  Fmax_attempts := Value;
end;

procedure TSignatureJobRequests.Setsigned_at(const Value: TDateTime);
begin
  Fsigned_at := Value;
end;

procedure TSignatureJobRequests.Setsigned_path(const Value: string);
begin
  Fsigned_path := Value;
end;

procedure TSignatureJobRequests.Setsourcepath(const Value: string);
begin
  Fsourcepath := Value;
end;

procedure TSignatureJobRequests.Setstatus(const Value: TSignatureJobRequestsStatus);
begin
  Fstatus := Value;
end;

function TSignatureJobRequests.signed_at: TDateTime;
begin
  result := Fsigned_at;
end;

function TSignatureJobRequests.signed_path: string;
begin
  result := Fsigned_path;
end;

function TSignatureJobRequests.sourcepath: string;
begin
  result := Fsourcepath;
end;

function TSignatureJobRequests.status: TSignatureJobRequestsStatus;
begin
  result := Fstatus;
end;

end.
