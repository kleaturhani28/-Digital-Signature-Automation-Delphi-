program DigitalSignatureSyncAutomation.Service.Client;

{$APPTYPE CONSOLE}
{$R *.res}
{$R 'DigitalSignatureSyncAutomation.Service.Client.Gateways.res' 'DigitalSignatureSyncAutomation.Service.Client.Gateways.rc'}

uses
  System.SysUtils,
  System.IOUtils,
  System.Generics.Collections,
  System.Rtti,
  System.Classes,
  System.IniFiles,
  Fido.Web.Server.Intf,
  Fido.Web.Server.Resources,
  Fido.Web.Server.Interpreter.Intf,
  Fido.Db.Connections.FireDac,
  Fido.Db.Connections.FireDac.PerThread,
  Fido.Db.StatementExecutor.FireDac,
  Fido.Db.Transaction.Handler.FireDac,
  Fido.Db.ScriptRunner.FireDac,
  FireDac.Phys,
  FireDac.Stan.Async,
  FireDac.Stan.Intf,
  FireDac.Stan.Def,
  FireDac.Stan.ExprFuncs,
  FireDac.Phys.Intf,
  FireDac.Phys.MySQL,
  FireDac.Phys.MySQLDef,
  FireDac.UI.Intf,
  FireDac.ConsoleUI.Wait,
  FireDac.Comp.UI,
  FireDac.DApt,
  Spring.Container,
  Spring.Logging,
  Spring.Logging.Loggers,
  Spring.Logging.Controller,
  Spring,
  Spring.Logging.Appenders,
  Fido.KVStore.Intf,
  Fido.Redis.Client.Intf,
  Fido.Redis.Client,
  Fido.Redis.KVStore,
  Fido.Logging.Appenders.PermanentFile,
  Fido.Api.Server.Intf,
  Fido.Http.Types,
  Fido.EventsDriven.Consumer.PubSub.Intf,
  Fido.EventsDriven.Producer.Intf,
  Fido.EventsDriven.Listener.Intf,
  Fido.EventsDriven.Listener.PubSub,
  Fido.EventsDriven.Publisher.Intf,
  Fido.EventsDriven.Publisher,
  Fido.EventsDriven.Subscriber.Intf,
  Fido.EventsDriven.Subscriber,
  Fido.EventsDriven.Attributes,
  Fido.Containers,
  Fido.StatementExecutor.Intf,
  Fido.Db.Transaction.Intf,
  Fido.Db.Transaction,
  Fido.Db.Transaction.Handler.Intf,
  Fido.Db.ScriptRunner.Intf,
  Fido.Api.Server.Brook,
  Fido.Db.Migrations.Model.Intf,
  Fido.Db.Migrations.Model,
  Fido.Db.Migrations.Repository.Intf,
  Fido.EventsDriven.Broker.PubSub.Intf,
  Fido.Memory.EventsDriven.Broker.PubSub,
  Fido.Redis.EventsDriven.Consumer.PubSub,
  Fido.Redis.EventsDriven.Producer.PubSub,
  Redis.Client,
  Redis.NetLib.INDY,
  Redis.Commons,
  Fido.Registration,
  Spring.Collections,
  FireDac.Comp.Client,
  Fido.Consul.DI.Registration,
  Vcl.Dialogs,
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
  DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Health in 'Presentation\Controller\DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Health.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.Repository.DbMigrations in '..\Shared\Persistence\Repositories\DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.Repository.DbMigrations.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Types in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.Types.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Utils in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.Utils.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.Constants.pas',
  Fido.CommandLine.Intf in 'C:\LibrariesDelphi\klethings\Fido.CommandLine.Intf.pas',
  Fido.CommandLine in 'C:\LibrariesDelphi\klethings\Fido.CommandLine.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf in '..\Callback\Domain\Entities\DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback in '..\Callback\Domain\Entities\DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback.Intf in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.HandleSignatureCallback.pas';

var
  Server: IApiServer;
  Container: IShared<TContainer>;
  IniFile: IShared<TMemIniFile>;
  CommandLine: IFidoCommandLine;

begin
{$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
{$ENDIF}
  try
    Container := Shared.Make<TContainer>(TContainer.Create);

    DigitalSignatureSyncAutomationServiceClientRegistrations.RegisterCommandLine(Container);
    CommandLine := Container.Resolve<IFidoCommandLine>;
    CommandLine.Parse;
    if CommandLine.HasErrors then
      raise Exception.Create(CommandLine.ErrorText);

    IniFile := Shared.Make<TMemIniFile>(TMemIniFile.Create(Container.Resolve<IConfigOptions>.IniFileName));

    Registration.RegisterFramework(Container);

    DigitalSignatureSyncAutomationServiceClientRegistrations.Register(Container, IniFile);

    Container.Build;

    Utils.DbMigrations.Run(Container.Resolve<IDatabaseMigrationsModel>);

    if Container.Resolve<IRunOptions>.CallBackServer then begin
      Server := Container.Resolve<IApiServer>;
      Server.RegisterResource(Container.Resolve<TCallbackApiServerController>);
      Server.RegisterResource(Container.Resolve<THealthApiServerController>);
      Server.SetActive(True);
{$IFDEF LINUX}
      while True do
        Sleep(1000);
{$ELSE}
      ReadLn;
{$ENDIF}
    end
    else begin
      Container.Resolve<IMainView>.Show;
    end;
  except
    on E: Exception do begin
      ExitCode := 1;
      Writeln(E.ClassName, ': ', E.Message);
    end;
  end;

end.
