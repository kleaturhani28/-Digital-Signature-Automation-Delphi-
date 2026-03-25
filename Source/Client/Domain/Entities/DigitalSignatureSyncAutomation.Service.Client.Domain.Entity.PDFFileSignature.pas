unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
  PDFFileSignature;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf;

type

  TPDFFileSignature = class(TInterfacedObject, IPDFFileSignature)
  private
    FinputDocuments: string;
    FcertificateUsername: string;
    FcertificatePassword: string;
    Ftitle: string;
    Fdescription: string;
    FsignatureType: string;
    // Fcallback: Icallback;

  public
    function certificatePassword: string;
    function certificateUsername: string;
    function description: string;
    function inputDocuments: string;
    function signatureType: string;
    function title: string;
    // function callback: Icallback;

    // procedure Setcallback(const Value: Icallback);
    procedure SetCertificatePassword(const Value: string);
    procedure SetCertificateUsername(const Value: string);
    procedure SetDescription(const Value: string);
    procedure SetinputDocuments(const Value: string);
    procedure SetSignatureType(const Value: string);
    procedure SetTitle(const Value: string);

    constructor Create;
  end;

implementation

{ TPDFFileSignature }


function TPDFFileSignature.certificatePassword: string;
begin
  result := FcertificatePassword;
end;

function TPDFFileSignature.certificateUsername: string;
begin
  result := FcertificateUsername;
end;

constructor TPDFFileSignature.Create;
begin
  inherited Create;
  FinputDocuments := '';
  FcertificateUsername := '';
  FcertificatePassword := '';
  Ftitle := 'PAdES Signature';
  Fdescription := 'Firma PAdES di un file base64"';
  FsignatureType := 'pades';
 // Fcallback := Tcallback.Create(Constants.Callback.UrlCallback);
end;

//function TPDFFileSignature.callback: Icallback;
//begin
//  result := Fcallback;
//end;

function TPDFFileSignature.description: string;
begin
  result := Fdescription;
end;

function TPDFFileSignature.inputDocuments: string;
begin
  result := FinputDocuments;
end;

//procedure TPDFFileSignature.Setcallback(const Value: Icallback);
//begin
//  Fcallback := Value;
//end;

function TPDFFileSignature.signatureType: string;
begin
  result := FsignatureType;
end;

function TPDFFileSignature.title: string;
begin
  result := Ftitle;
end;

procedure TPDFFileSignature.SetCertificatePassword(const Value: string);
begin
  FcertificatePassword := Value;
end;

procedure TPDFFileSignature.SetCertificateUsername(const Value: string);
begin
  FcertificateUsername := Value;
end;

procedure TPDFFileSignature.SetDescription(const Value: string);
begin
  Fdescription := Value;
end;

procedure TPDFFileSignature.SetinputDocuments(const Value: string);
begin
  FinputDocuments := Value;
end;

procedure TPDFFileSignature.SetSignatureType(const Value: string);
begin
  FsignatureType := Value;
end;

procedure TPDFFileSignature.SetTitle(const Value: string);
begin
  Ftitle := Value;
end;


end.
