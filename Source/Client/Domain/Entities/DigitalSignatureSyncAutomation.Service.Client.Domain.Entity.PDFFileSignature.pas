unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  Spring.Collections,
  Spring,
  Fido.Utilities;

type

  TSignMeta = class(TInterfacedObject, ISignMeta)
  private
    FMessageText: string;
    FSubject: string;
  public
    function MessageText: string;
    function Subject: string;

    procedure SetMessageText(const Value: string);
    procedure SetSubject(const Value: string);

  end;

  TSignField = class(TInterfacedObject, ISignField)
  private
    FFieldType: string;
    FHeight: Double;
    FIdentifier: Integer;
    FPage: Integer;
    FPositionX: Double;
    FPositionY: Double;
    FWidth: Double;

  public
    function FieldType: string;
    function Height: Double;
    function Identifier: Integer;
    function Page: Integer;
    function PositionX: Double;
    function PositionY: Double;
    function Width: Double;

    procedure SetFieldType(const Value: string);
    procedure SetHeight(const Value: Double);
    procedure SetIdentifier(const Value: Integer);
    procedure SetPage(const Value: Integer);
    procedure SetPositionX(const Value: Double);
    procedure SetPositionY(const Value: Double);
    procedure SetWidth(const Value: Double);

  end;

  TEnvelopeDistribute = class(TInterfacedObject, IEnvelopeDistribute)
  private
    FEnvelopeId: string;

  public
    function EnvelopeId: string;
    procedure SetEnvelopeId(const Value: string);
  end;

  TSignRecipient = class(TInterfacedObject, ISignRecipient)
  private
    FEmail: string;
    FName: string;
    FRole: TSignRecipientRoles;
    FFields: IList<ISignField>;
    FFieldsFactory: Func<ISignField>;
    FSigningOrder: Integer;

  public
    function AddFields: ISignField;
    function Email: string;
    function Fields: IReadOnlyList<ISignField>;
    function Name: string;
    function Role: TSignRecipientRoles;
    function SigningOrder: Integer;

    procedure SetEmail(const Value: string);
    procedure SetName(const Value: string);
    procedure SetRole(const Value: TSignRecipientRoles);
    procedure SetSigningOrder(const Value: Integer);

    constructor Create(const FieldsFactory: Func<ISignField>);
  end;

  TPDFFileDocumensoSignature = class(TInterfacedObject, IPDFFileDocumensoSignature)
  private
    FDocumentType: string;
    FTitle: string;
    FRecipients: IList<ISignRecipient>;
    FRecipientsFactory: Func<ISignRecipient>;
    FMeta: ISignMeta;
    FPdfFilePath: string;
    FExternalId: string;

  public
    function DocumentType: string;
    function Title: string;
    function Recipients: IReadOnlyList<ISignRecipient>;
    function AddRecipients: ISignRecipient;
    function Meta: ISignMeta;
    function PdfFilePath: string;
    function ExternalId: string;

    procedure SetExternalId(const Value: string);
    procedure SetMeta(const Value: ISignMeta);
    procedure SetPdfFilePath(const Value: string);
    procedure SetDocumentType(const Value: string);
    procedure SetTitle(const Value: string);

    constructor Create(const RecipientsFactory: Func<ISignRecipient>);

  end;

implementation

{ TPDFFileDocumensoSignature }

function TPDFFileDocumensoSignature.AddRecipients: ISignRecipient;
begin
  result := FRecipientsFactory();
  FRecipients.Add(result);
end;

constructor TPDFFileDocumensoSignature.Create(const RecipientsFactory: Func<ISignRecipient>);
begin
  inherited Create;
  FRecipientsFactory := Utilities.CheckNotNullAndSet<Func<ISignRecipient>>(RecipientsFactory, 'RecipientsFactory');
  FRecipients := TCollections.CreateList<ISignRecipient>;
end;

function TPDFFileDocumensoSignature.DocumentType: string;
begin
  result := FDocumentType;
end;

function TPDFFileDocumensoSignature.ExternalId: string;
begin
  result := FExternalId;
end;

function TPDFFileDocumensoSignature.Meta: ISignMeta;
begin
  result := FMeta;
end;

function TPDFFileDocumensoSignature.PdfFilePath: string;
begin
  result := FPdfFilePath;
end;

function TPDFFileDocumensoSignature.Recipients: IReadOnlyList<ISignRecipient>;
begin
  result := FRecipients.AsReadOnly;
end;

procedure TPDFFileDocumensoSignature.SetDocumentType(const Value: string);
begin
  FDocumentType := Value;
end;

procedure TPDFFileDocumensoSignature.SetExternalId(const Value: string);
begin
  FExternalId := Value;
end;

procedure TPDFFileDocumensoSignature.SetMeta(const Value: ISignMeta);
begin
  FMeta := Value;
end;

procedure TPDFFileDocumensoSignature.SetPdfFilePath(const Value: string);
begin
  FPdfFilePath := Value;
end;

procedure TPDFFileDocumensoSignature.SetTitle(const Value: string);
begin
  FTitle := Value;
end;

function TPDFFileDocumensoSignature.Title: string;
begin
  result := FTitle;
end;

function TSignRecipient.AddFields: ISignField;
begin
  result := FFieldsFactory();
  FFields.Add(result);
end;

constructor TSignRecipient.Create(const FieldsFactory: Func<ISignField>);
begin
  inherited Create;
  FFieldsFactory := Utilities.CheckNotNullAndSet<Func<ISignField>>(FieldsFactory, 'FieldsFactory');
  FFields := TCollections.CreateList<ISignField>;
end;

function TSignRecipient.Email: string;
begin
  result := FEmail;
end;

function TSignRecipient.Fields: IReadOnlyList<ISignField>;
begin
  result := FFields.AsReadOnly;
end;

function TSignRecipient.Name: string;
begin
  result := FName;
end;

function TSignRecipient.Role: TSignRecipientRoles;
begin
  result := FRole;
end;

procedure TSignRecipient.SetEmail(const Value: string);
begin
  FEmail := Value;
end;

procedure TSignRecipient.SetName(const Value: string);
begin
  FName := Value;
end;

procedure TSignRecipient.SetRole(const Value: TSignRecipientRoles);
begin
  FRole := Value;
end;

procedure TSignRecipient.SetSigningOrder(const Value: Integer);
begin
  FSigningOrder := Value;
end;

function TSignRecipient.SigningOrder: Integer;
begin
  result := FSigningOrder;
end;

function TEnvelopeDistribute.EnvelopeId: string;
begin
  result := FEnvelopeId;
end;

procedure TEnvelopeDistribute.SetEnvelopeId(const Value: string);
begin
  FEnvelopeId := Value;
end;

function TSignField.FieldType: string;
begin
  result := FFieldType;
end;

function TSignField.Height: Double;
begin
  result := FHeight;
end;

function TSignField.Identifier: Integer;
begin
  result := FIdentifier;
end;

function TSignField.Page: Integer;
begin
  result := FPage;
end;

function TSignField.PositionX: Double;
begin
  result := FPositionX;
end;

function TSignField.PositionY: Double;
begin
  result := FPositionY;
end;

procedure TSignField.SetFieldType(const Value: string);
begin
  FFieldType := Value;
end;

procedure TSignField.SetHeight(const Value: Double);
begin
  FHeight := Value;
end;

procedure TSignField.SetIdentifier(const Value: Integer);
begin
  FIdentifier := Value;
end;

procedure TSignField.SetPage(const Value: Integer);
begin
  FPage := Value;
end;

procedure TSignField.SetPositionX(const Value: Double);
begin
  FPositionX := Value;
end;

procedure TSignField.SetPositionY(const Value: Double);
begin
  FPositionY := Value;
end;

procedure TSignField.SetWidth(const Value: Double);
begin
  FWidth := Value;
end;

function TSignField.Width: Double;
begin
  result := FWidth;
end;

function TSignMeta.MessageText: string;
begin
  result := FMessageText;
end;

procedure TSignMeta.SetMessageText(const Value: string);
begin
  FMessageText := Value;
end;

procedure TSignMeta.SetSubject(const Value: string);
begin
  FSubject := Value;
end;

function TSignMeta.Subject: string;
begin
  result := FSubject;
end;

end.
