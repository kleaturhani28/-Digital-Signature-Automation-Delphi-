unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.Signatories.Intf;

type

  TSignatureJobRequestsStatus = (sjrsPending, sjrsProcessing, sjrsSigned, sjrsFailed);

  ISignatureJobRequests = interface(IInvokable)
    ['{3F0ADDD4-592B-4611-857E-6222FA128D18}']
    function id: Integer;
    function sourcepath: string;
    function status: TSignatureJobRequestsStatus;
    function attempts: integer;
    function max_attempts: integer;
    function external_id: string;
    function signed_path: string;
    function last_error: string;
    function created_at: TDateTime;
    function signed_at: TDateTime;

    procedure Setid(const Value: Integer);
    procedure Setsourcepath(const Value: string);
    procedure Setstatus(const Value: TSignatureJobRequestsStatus);
    procedure Setattempts(const Value: Integer);
    procedure Setmax_attempts(const Value: integer);
    procedure Setexternal_id(const Value: string);
    procedure Setsigned_path(const Value: string);
    procedure Setlast_error(const Value: string);
    procedure Setcreated_at(const Value: TDateTime);
    procedure Setsigned_at(const Value: TDateTime);
  end;

implementation

end.
