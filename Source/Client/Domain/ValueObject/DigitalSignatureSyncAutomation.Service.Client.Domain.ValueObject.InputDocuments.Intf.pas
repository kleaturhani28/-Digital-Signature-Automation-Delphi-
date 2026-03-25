unit DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.InputDocuments.Intf;

interface

uses
  SysUtils,
  Classes,
  NetEncoding,
  System.JSON.Types;

type

  TInputDocument = record
  strict private
    FSourceType: string;
    FPayload: string;
  public
    function SourceType: string;
    function Payload: string;

    constructor Create(const ASourceType, APayload: string);

    class function PDFFile(const FilePath: string): TInputDocument; static;
    class function FileToBase64Payload(const FilePath: string): string; static;
  end;

implementation

{ TInputDocument }

constructor TInputDocument.Create(const ASourceType, APayload: string);
begin
  if ASourceType.IsEmpty or APayload.IsEmpty then
    raise Exception.Create('SourceType o Payload vuoti');

  FSourceType := 'base64';
  FPayload := APayload.Trim;
end;

class function TInputDocument.FileToBase64Payload(const FilePath: string): string;
var
  FileStream: TFileStream;
  FileBytes: TBytes;
  Encoder: TBase64Encoding;
begin
  FileStream := TFileStream.Create(FilePath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(FileBytes, FileStream.Size);
    FileStream.Position := 0;
    FileStream.ReadBuffer(FileBytes[0], Length(FileBytes));
  finally
    FileStream.Free;
  end;

  Encoder := TBase64Encoding.Create;
  try
    Result := Encoder.EncodeBytesToString(FileBytes);
  finally
    Encoder.Free;
  end;

  if Result.IsEmpty then
    raise Exception.Create('Payload Base64 è vuoto!');

end;

function TInputDocument.Payload: string;
begin
  Result := FPayload;
end;

class function TInputDocument.PDFFile(const FilePath: string): TInputDocument;
var
  Payload: string;
  FS: TFileStream;
  SL: TStringList;
begin
  FS := TFileStream.Create(FilePath, fmOpenRead);
  try
    SL := TStringList.Create;
    try
      FS.Position := 0;
      SL.LoadFromStream(FS);
      Payload := TNetEncoding.Base64String.Encode(SL.Text);
    finally
      SL.Free;
    end;
  finally
    FS.Free;
  end;

  if Payload.IsEmpty then
    raise Exception.Create('Payload è vuoto dopo codifica Base64!');

 // Result := TInputDocument.Create('base64', Payload);
end;

function TInputDocument.SourceType: string;
begin
  Result := FSourceType;
end;


end.
