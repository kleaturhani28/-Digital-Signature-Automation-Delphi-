unit DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
  PDFFileSignature.Intf;

interface

type
  IPDFFileSignature = interface
    ['{68D1F9FE-8E8D-4452-9BE3-F6C97BEAEF8B}']
    function inputDocuments: string;
    function certificateUsername: string;
    function certificatePassword: string;
    function title: string;
    function description: string;
    function signatureType: string;
    // function callback: Icallback;

    procedure SetinputDocuments(const Value: string);
    procedure SetCertificateUsername(const Value: string);
    procedure SetCertificatePassword(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetDescription(const Value: string);
    procedure SetSignatureType(const Value: string);
    // procedure Setcallback(const Value: Icallback);
  end;

implementation

end.
