unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf;

interface

type

  ISignatureJobRequestsLog = interface(IInvokable)
    ['{AD3FC906-BDD5-48A0-B2D1-AAC5936BACE9}']
    function id: Integer;
    function job_id: integer;
    function level: string;
    function code: string;
    function &message: string;
    function ts: string;

    procedure Setid(const Value: Integer);
    procedure Setjob_id(const Value: Integer);
    procedure Setlevel(const Value: string);
    procedure Setcode(const Value: string);
    procedure Setmessage(const Value: string);
    procedure Setts(const Value: string);
  end;

implementation

end.
