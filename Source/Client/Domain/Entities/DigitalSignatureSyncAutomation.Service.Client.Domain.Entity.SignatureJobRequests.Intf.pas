unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
  SignatureJobRequests.Intf;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.Signatories.Intf;

type

  ISignatureJobRequests = interface(IInvokable)
    ['{3F0ADDD4-592B-4611-857E-6222FA128D18}']
    function ID: Integer;
    function TipoApi: string;
    function Firmatari: TSignatories;
    function FileInput: string;
    function Stato: Integer;
    function DateIns: TDateTime;
    function DateFirma: TDateTime;
    function MAX_RUN: Integer;
    function ACTUAL_RUN: Integer;
    function ExternalID: string;
    function Family: string;
    function Fidd: string;
    function UpdateFields: string;

    procedure SetID(const Value: Integer);
    procedure SetTipoApi(const Value: string);
    procedure SetFirmatari(const Value: TSignatories);
    procedure SetStato(const Value: Integer);
    procedure SetFileInput(const Value: string);
    procedure SetDateIns(const Value: TDateTime);
    procedure SetDateFirma(const Value: TDateTime);
    procedure SetMAX_RUN(const Value: Integer);
    procedure SetACTUAL_RUN(const Value: Integer);
    procedure SetExternalID(const Value: string);
    procedure SetFamily(const Value: string);
    procedure SetFidd(const Value: string);
    procedure SetUpdateFields(const Value: string);
  end;

implementation

end.
