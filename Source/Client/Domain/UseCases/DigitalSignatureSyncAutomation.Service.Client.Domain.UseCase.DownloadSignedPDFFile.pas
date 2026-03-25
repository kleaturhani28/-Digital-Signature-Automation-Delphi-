unit DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.
  DownloadSignedPDFFile;

interface

uses

  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf,
  Spring,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
    SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.
    PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.
    SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.
    SignatureJobRequestsLog.Intf;

type

  TDownloadSignedPDFFileUseCase = class(TInterfacedObject,
    IDownloadSignedPDFFileUseCase)
  private const
    MaxDownloadRetry = 20;
    DownloadRetryTime = 1000;
  private
    FEntityJobRequestFactory: Func<ISignatureJobRequests>;
    FLogger: ILogger;
    FPDFFileSignature: IPDFFileSignature;
    FRepositoryJobRequests: ISignatureJobRequestsRepository;
    FRepositoryJobLog: ISignatureJobRequestsLogRepository;
  public
    function Run(const ID_Richieste_Firma: string): string;

    constructor Create(const RepositoryJobLog
      : ISignatureJobRequestsLogRepository;
      const EntityJobRequestFactory: Func<ISignatureJobRequests>;
      const RepositoryJobRequests: ISignatureJobRequestsRepository;
      const Logger: ILogger);

  end;

implementation

constructor TDownloadSignedPdfUseCase.Create(const RepositoryJobLog
  : ISignatureJobRequestsLogRepository;
  const EntityJobRequestFactory: Func<ISignatureJobRequests>;
  const RepositoryJobRequests: ISignatureJobRequestsRepository;
  const Logger: ILogger);
begin
  inherited Create;
  FRepositoryJobLog := Utilities.CheckNotNullAndSet(RepositoryJobLog,
    'RepositoryJobLog');
  FEntityJobRequestFactory := Utilities.CheckNotNullAndSet < Func <
    ISignatureJobRequests >> (EntityJobRequestFactory, 'EntityJobRequestFactory');
  FRepositoryJobRequests := Utilities.CheckNotNullAndSet(RepositoryJobRequests,
    'RepositoryJobRequests');
  FLogger := Utilities.CheckNotNullAndSet(Logger, 'Logger');
end;

function TDownloadSignedPdfUseCase.Run(const ID_Richieste_Firma
  : string): string;
var
  WebServer: IShared<THTTPClient>;
  PDFResponse: IHttpResponse;
  PDFFile: IShared<TFileStream>;
  PDFFileName: string;
  EntityRequest: ISignatureRequests;
  URL, Token: string;
  EntityLog: ISignatureRequestsLog;
begin
  EntityRequest := FRepositoryRequests.GetPDFByExternalId(ID_Richieste_Firma);
  URL := Format('%s/signatures/%s/signedDocument', [Constants.Endpoint.UrlGET,
    EntityRequest.ExternalID]);

  WebServer := Shared.Make(THTTPClient.Create);
  WebServer.SecureProtocols := [THTTPSecureProtocol.SSL2,
    THTTPSecureProtocol.SSL3, THTTPSecureProtocol.TLS1,
    THTTPSecureProtocol.TLS11, THTTPSecureProtocol.TLS12,
    THTTPSecureProtocol.TLS13];

  Token := Utils.Authorization.LoadBearerToken;
  WebServer.CustomHeaders['Authorization'] := Token;

  try
    Retries.Run(
      procedure
      begin
        PDFResponse := WebServer.Get(URL);
        if PDFResponse.StatusCode <> 200 then
          raise EDownloadSignedPdfException.CreateFmt
            ('HTTP Error: %d - %s (Content: %s)', [PDFResponse.StatusCode,
            PDFResponse.StatusText, PDFResponse.ContentAsString]);
      end,
      function(const E: Exception): Boolean
      begin
        FLogger.Warn('Signed PDF error downloading from "%s" and retry',
          [FEntityRequestFactory.ExternalID], E);
        result := True;
      end, MaxDownloadRetry, DownloadRetryTime);

    PDFFileName := EntityRequest.FileInput;

    if not TDirectory.Exists(ExtractFilePath(PDFFileName)) then
      TDirectory.CreateDirectory(ExtractFilePath(PDFFileName));

    PDFResponse.ContentStream.Position := 0;
    PDFFile := Shared.Make(TFileStream.Create(PDFFileName, fmCreate));
    PDFFile.CopyFrom(PDFResponse.ContentStream, PDFResponse.ContentStream.Size);

    if not TFile.Exists(PDFFileName) then
      raise Exception.CreateFmt('HTTP download PDF Error: File "%s" not found',
        [PDFFileName]);
  except
    on E: Exception do
    begin
      EntityLog := FRepositoryLog.New;
      EntityLog.SetERROR_CODE('DOWNLOAD ERROR');
      EntityLog.SetERROR_MESSAGE(Format('FROM: %s - FILENAME: %s',
        [URL, PDFFileName, E.Message]));
      EntityLog.SetDATE_RUN(Now);
      EntityLog.SetID_Signature_Requests(-1);
      FRepositoryLog.Store(EntityLog);

      raise;
    end;
  end;
end;

end.
