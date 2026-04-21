unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf;

interface

uses
  Spring.Collections;

type

  ISignField = interface(IInvokable)
    ['{48348AF5-AA50-4159-98AA-911100500581}']
    function Identifier: Integer;
    function FieldType: string;
    function Page: Integer;
    function PositionX: Double;
    function PositionY: Double;
    function Width: Double;
    function Height: Double;

    procedure SetIdentifier(const Value: Integer);
    procedure SetFieldType(const Value: string);
    procedure SetPage(const Value: Integer);
    procedure SetPositionX(const Value: Double);
    procedure SetPositionY(const Value: Double);
    procedure SetWidth(const Value: Double);
    procedure SetHeight(const Value: Double);
  end;

  TSignRecipientRoles = (tsrrSIGNER, tsrrAPPROVER, tsrrCC, tsrrVIEWER);

  ISignRecipient = interface(IInvokable)
    ['{07485F84-5BF0-448E-9933-1D480BBE1F7A}']
    function Email: string;
    function Name: string;
    function Role: TSignRecipientRoles;
    function SigningOrder: Integer;
    function Fields: IReadOnlyList<ISignField>;
    function AddFields: ISignField;

    procedure SetEmail(const Value: string);
    procedure SetName(const Value: string);
    procedure SetRole(const Value: TSignRecipientRoles);
    procedure SetSigningOrder(const Value: Integer);
  end;

  ISignMeta = interface(IInvokable)
    ['{2BE01BA8-8A29-45BD-A88F-598B89E228EF}']
    function Subject: string;
    function MessageText: string;

    procedure SetSubject(const Value: string);
    procedure SetMessageText(const Value: string);
  end;

  IPDFFileDocumensoSignature = interface(IInvokable)
    ['{68D1F9FE-8E8D-4452-9BE3-F6C97BEAEF8B}']
    function DocumentType: string;
    function Title: string;
    function Meta: ISignMeta;
    function PdfFilePath: string;
    function ExternalId: string;
    function Recipients: IReadOnlyList<ISignRecipient>;
    function AddRecipients: ISignRecipient;

    // function callback: Icallback;

    procedure SetDocumentType(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetMeta(const Value: ISignMeta);
    procedure SetPdfFilePath(const Value: string);
    procedure SetExternalId(const Value: string);

  // procedure Setcallback(const Value: Icallback);
  end;

  IEnvelopeDistribute = interface(IInvokable)
    ['{2FBD7486-5711-4FB6-A7A2-75D2E95E553B}']
    function EnvelopeId: string;
    procedure SetEnvelopeId(const Value: string);
  end;

implementation

end.
