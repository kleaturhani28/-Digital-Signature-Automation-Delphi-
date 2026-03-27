unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf;

type

  TSignatureJobRequestsLog = class(TInterfacedObject, ISignatureJobRequestsLog)
  private
    Fmessage: string;
    Fcode: string;
    Fid: Integer;
    Fjob_id: integer;
    Flevel: string;
    Fts: string;

  public
    function &message: string;
    function code: string;
    function id: Integer;
    function job_id: integer;
    function level: string;
    function ts: string;

    procedure Setcode(const Value: string);
    procedure Setid(const Value: Integer);
    procedure Setjob_id(const Value: Integer);
    procedure Setlevel(const Value: string);
    procedure Setmessage(const Value: string);
    procedure Setts(const Value: string);
  end;

implementation

function TSignatureJobRequestsLog.&message: string;
begin
  result := Fmessage;
end;

function TSignatureJobRequestsLog.code: string;
begin
  result := Fcode;
end;

function TSignatureJobRequestsLog.id: Integer;
begin
  result := Fid;
end;

function TSignatureJobRequestsLog.job_id: integer;
begin
  result := Fjob_id;
end;

function TSignatureJobRequestsLog.level: string;
begin
  result := Flevel;
end;

procedure TSignatureJobRequestsLog.Setcode(const Value: string);
begin
  Fcode := Value;
end;

procedure TSignatureJobRequestsLog.Setid(const Value: Integer);
begin
  Fid := Value;
end;

procedure TSignatureJobRequestsLog.Setjob_id(const Value: Integer);
begin
  Fjob_id := Value;
end;

procedure TSignatureJobRequestsLog.Setlevel(const Value: string);
begin
  Flevel := Value;
end;

procedure TSignatureJobRequestsLog.Setmessage(const Value: string);
begin
  Fmessage := Value;
end;

procedure TSignatureJobRequestsLog.Setts(const Value: string);
begin
  Fts := Value;
end;

function TSignatureJobRequestsLog.ts: string;
begin
  result := Fts;
end;

end.
