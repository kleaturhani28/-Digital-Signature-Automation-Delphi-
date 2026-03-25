unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
  SignatureJobRequests;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.Signatories.Intf;

type

  TSignatureJobRequests = class(TInterfacedObject, ISignatureJobRequests)
  private
    FID: Integer;
    FDateIns: TDateTime;
    FTipoApi: string;
    FDateFirma: TDateTime;
    FStato: Integer;
    FFirmatari: TSignatories;
    FACTUAL_RUN: Integer;
    FMAX_RUN: Integer;
    FFileInput: string;
    FExternalID: string;
    FFamily: string;
    FFidd: string;
    FUpdateFields: string;

  public
    function DateFirma: TDateTime;
    function DateIns: TDateTime;
    function Firmatari: TSignatories;
    function ID: Integer;
    function Stato: Integer;
    function TipoApi: string;
    function ACTUAL_RUN: Integer;
    function MAX_RUN: Integer;
    function FileInput: string;
    function ExternalID: string;
    function Family: string;
    function Fidd: string;
    function UpdateFields: string;

    procedure SetExternalID(const Value: string);
    procedure SetFileInput(const Value: string);
    procedure SetDateFirma(const Value: TDateTime);
    procedure SetDateIns(const Value: TDateTime);
    procedure SetFirmatari(const Value: TSignatories);
    procedure SetID(const Value: Integer);
    procedure SetStato(const Value: Integer);
    procedure SetTipoApi(const Value: string);
    procedure SetACTUAL_RUN(const Value: Integer);
    procedure SetMAX_RUN(const Value: Integer);
    procedure SetFamily(const Value: string);
    procedure SetFidd(const Value: string);
    procedure SetUpdateFields(const Value: string);

    constructor Create;

  end;

implementation

{ TSignatureJobRequests }

constructor TSignatureJobRequests.Create;
begin
  inherited Create;
  FID := -1;
  FDateIns := Now;
  FTipoApi := 'Interno';
  FDateFirma := 0;
  FStato := 0;
  FMAX_RUN := 0;
  FACTUAL_RUN := 0;
end;

function TSignatureJobRequests.ACTUAL_RUN: Integer;
begin
  Result := FACTUAL_RUN;
end;

function TSignatureJobRequests.DateFirma: TDateTime;
begin
  Result := FDateFirma;
end;

function TSignatureJobRequests.DateIns: TDateTime;
begin
  Result := FDateIns;
end;

function TSignatureJobRequests.ExternalID: string;
begin
  Result := FExternalID;
end;

function TSignatureJobRequests.FileInput: string;
begin
  Result := FFileInput;
end;

function TSignatureJobRequests.Firmatari: TSignatories;
begin
  Result := FFirmatari;
end;

function TSignatureJobRequests.ID: Integer;
begin
  Result := FID;
end;

function TSignatureJobRequests.MAX_RUN: Integer;
begin
  Result := FMAX_RUN;
end;

procedure TSignatureJobRequests.SetACTUAL_RUN(const Value: Integer);
begin
  FACTUAL_RUN := Value;
end;

procedure TSignatureJobRequests.SetDateFirma(const Value: TDateTime);
begin
  FDateFirma := Value;
end;

procedure TSignatureJobRequests.SetDateIns(const Value: TDateTime);
begin
  FDateIns := Value;
end;

procedure TSignatureJobRequests.SetExternalID(const Value: string);
begin
  FExternalID := Value;
end;

procedure TSignatureJobRequests.SetFileInput(const Value: string);
begin
  FFileInput := Value;
end;

procedure TSignatureJobRequests.SetFirmatari(const Value: TSignatories);
begin
  FFirmatari := Value;
end;

procedure TSignatureJobRequests.SetID(const Value: Integer);
begin
  FID := Value;
end;

procedure TSignatureJobRequests.SetMAX_RUN(const Value: Integer);
begin
  FMAX_RUN := Value;
end;

procedure TSignatureJobRequests.SetStato(const Value: Integer);
begin
  FStato := Value;
end;

procedure TSignatureJobRequests.SetTipoApi(const Value: string);
begin
  FTipoApi := Value;
end;

function TSignatureJobRequests.Stato: Integer;
begin
  Result := FStato;
end;

function TSignatureJobRequests.TipoApi: string;
begin
  Result := FTipoApi;
end;

function TSignatureJobRequests.Family: string;
begin
  Result := FFamily;
end;

function TSignatureJobRequests.Fidd: string;
begin
  Result := FFidd;
end;

procedure TSignatureJobRequests.SetFamily(const Value: string);
begin
  FFamily := Value;
end;

procedure TSignatureJobRequests.SetFidd(const Value: string);
begin
  FFidd := Value;
end;

procedure TSignatureJobRequests.SetUpdateFields(const Value: string);
begin
  FUpdateFields := Value;
end;

function TSignatureJobRequests.UpdateFields: string;
begin
  Result := FUpdateFields;
end;

end.
