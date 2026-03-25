program DigitalSignatureSyncAutomation.Service.Client;

{$APPTYPE CONSOLE}

{$R *.res}



{$R 'DigitalSignatureSyncAutomation.Service.Client.Gateways.res' 'DigitalSignatureSyncAutomation.Service.Client.Gateways.rc'}

uses
  System.SysUtils,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.ArchiveService.Intf in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.ArchiveService.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.ArchiveService in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.ArchiveService.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf in 'Domain\DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf in 'Domain\DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf in 'Domain\DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequests.Intf in 'Persistence\Gateways\DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequests.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequestsLog.Intf in 'Persistence\Gateways\DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequestsLog.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureSignerService.Intf in 'Persistence\Gateways\DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureSignerService.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequests in 'Persistence\Repositories\DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequests.pas',
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequestsLog in 'Persistence\Repositories\DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequestsLog.pas',
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureSignerService in 'Persistence\Repositories\DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureSignerService.pas',
  DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main.Intf in 'Presentation\ViewModels\DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main in 'Presentation\ViewModels\DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main.pas',
  DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main.Intf in 'Presentation\Views\DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main in 'Presentation\Views\DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main.pas',
  DigitalSignatureSyncAutomation.Service.Client.Registrations in 'DigitalSignatureSyncAutomation.Service.Client.Registrations.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.Signatories.Intf in 'Domain\ValueObject\DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.Signatories.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.InputDocuments.Intf in 'Domain\ValueObject\DigitalSignatureSyncAutomation.Service.Client.Domain.ValueObject.InputDocuments.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog.pas',
  DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Callback in 'Presentation\Controller\DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Callback.pas',
  DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Health in 'Presentation\Controller\DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Health.pas';

begin
  try
    { TODO -oUser -cConsole Main : Insert code here }
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
