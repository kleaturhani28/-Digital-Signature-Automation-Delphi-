unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
  SignatureJobRequestsLog;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf;

type

  TSignatureJobRequestsLog = class(TInterfacedObject, ISignatureJobRequestsLog)
  private
    FDATE_RUN: TDateTime;
    FERROR_CODE: string;
    FERROR_MESSAGE: string;
    FID: Integer;
    FID_Signature_Requests: Integer;

  public
    function DATE_RUN: TDateTime;
    function ERROR_CODE: string;
    function ERROR_MESSAGE: string;
    function ID: Integer;
    function ID_Signature_Requests: Integer;

    procedure SetDATE_RUN(const Value: TDateTime);
    procedure SetERROR_CODE(const Value: string);
    procedure SetERROR_MESSAGE(const Value: string);
    procedure SetID(const Value: Integer);
    procedure SetID_Signature_Requests(const Value: Integer);
  end;

implementation

{ TSignatureJobRequestsLog }

function TSignatureJobRequestsLog.DATE_RUN: TDateTime;
begin
  Result := FDATE_RUN;
end;

function TSignatureJobRequestsLog.ERROR_CODE: string;
begin
  Result := FERROR_CODE;
end;

function TSignatureJobRequestsLog.ERROR_MESSAGE: string;
begin
  Result := FERROR_MESSAGE;
end;

function TSignatureJobRequestsLog.ID: Integer;
begin
  Result := FID;
end;

function TSignatureJobRequestsLog.ID_Signature_Requests: Integer;
begin
  Result := FID_Signature_Requests;
end;

procedure TSignatureJobRequestsLog.SetDATE_RUN(const Value: TDateTime);
begin
  FDATE_RUN := Value;
end;

procedure TSignatureJobRequestsLog.SetERROR_CODE(const Value: string);
begin
  FERROR_CODE := Value;
end;

procedure TSignatureJobRequestsLog.SetERROR_MESSAGE(const Value: string);
begin
  FERROR_MESSAGE := Value;
end;

procedure TSignatureJobRequestsLog.SetID(const Value: Integer);
begin
  FID := Value;
end;

procedure TSignatureJobRequestsLog.SetID_Signature_Requests(const Value: Integer);
begin
  FID_Signature_Requests := Value;
end;

end.
