program DigitalSignatureSyncAutomation.Service.Callback;

{$APPTYPE CONSOLE}

{$R *.res}

{$R 'DigitalSignatureSyncAutomation.Service.Callback.Gateways.res' 'DigitalSignatureSyncAutomation.Service.Callback.Gateways.rc'}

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
  Fido.CommandLine.Intf,
  Fido.CommandLine,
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
  VSoft.CommandLine.Options,
  Redis.Commons,
  Fido.Registration,
  Spring.Collections,
  FireDac.Comp.Client,
  Fido.Consul.DI.Registration,
  Vcl.Dialogs,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf
      in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback
      in 'Domain\Entities\DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.Intf
      in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification
      in 'Domain\UseCases\DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Repository.CallbackRequest.Intf
      in 'Domain\DigitalSignatureSyncAutomation.Service.Callback.Domain.Repository.CallbackRequest.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Persistence.Repository.CallbackRequest
      in 'Persistence\Repositories\DigitalSignatureSyncAutomation.Service.Callback.Persistence.Repository.CallbackRequest.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Persistence.Gateway.Callback.Intf
      in 'Persistence\Gateways\DigitalSignatureSyncAutomation.Service.Callback.Persistence.Gateway.Callback.Intf.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Presentation.Consumer.IDReady
      in 'Presentation\Consumers\DigitalSignatureSyncAutomation.Service.Callback.Presentation.Consumer.IDReady.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Presentation.Controller.Health
      in 'Presentation\Controller\DigitalSignatureSyncAutomation.Service.Callback.Presentation.Controller.Health.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants
      in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.Constants.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.Repository.DbMigrations
      in '..\Shared\Persistence\Repositories\DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.Repository.DbMigrations.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine
      in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Types
      in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.Types.pas',
  DigitalSignatureSyncAutomation.Service.Client.Shared.Utils
      in '..\Shared\DigitalSignatureSyncAutomation.Service.Client.Shared.Utils.pas',
  DigitalSignatureSyncAutomation.Service.Callback.Registrations
      in 'DigitalSignatureSyncAutomation.Service.Callback.Registrations.pas';

var
  Server: IApiServer;
  Container: IShared<TContainer>;
  IniFile: IShared<TMemIniFile>;
  CommandLine: IFidoCommandline;
  FDCursor: IShared<TFDGUIxWaitCursor>;
  EventsDrivenSubscriber: IEventsDrivenSubscriber;

begin
{$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
{$ENDIF}
  try
    Container := Shared.Make(TContainer.Create);

    DigitalSignatureSyncAutomationServiceCallbackRegistrations.RegisterCommandLine(Container);
    CommandLine := Container.Resolve<IFidoCommandline>;
    CommandLine.Parse;
    if CommandLine.HasErrors then
      raise Exception.Create(CommandLine.ErrorText);

    IniFile := Shared.Make(TMemIniFile.Create(Container.Resolve<IConfigOptions>.IniFilename));

    Fido.Registration.Registration.RegisterFramework(Container);
{$IF defined(CONSUL)}
    Fido.Consul.DI.Registration.Register(Container, IniFile);
{$ENDIF}
    DigitalSignatureSyncAutomationServiceCallbackRegistrations.Register(Container, IniFile);

    Container.Build;
    Container.Resolve<ILogger>.Info('Container built');

    EventsDrivenSubscriber := Container.Resolve<IEventsDrivenSubscriber>;
    Container.Resolve<ILogger>.Info('Subscriber created');

    FDCursor := Shared.Make<TFDGUIxWaitCursor>(Utils.Db.InitializeFireDacCursor);
    Container.Resolve<ILogger>.Info('FireDAC cursor ok');

    //    Utils.DbMigrations.Run(Container.Resolve<IDatabaseMigrationsModel>);
    //    Container.Resolve<ILogger>.Info('Migrations done');

    Server := Container.Resolve<IApiServer>;
    Container.Resolve<ILogger>.Info('Api server built');

    Server.RegisterResource(Container.Resolve<THealthApiServerController>);
    Container.Resolve<ILogger>.Info('Health controller ok');

    EventsDrivenSubscriber.RegisterConsumer(Container.Resolve<TCallbackVariableIDReadyConsumer>);
    Container.Resolve<ILogger>.Info('Consumer ok');

    Server.SetActive(True);
    Container.Resolve<ILogger>.Info('WebServer active');
{$IFDEF LINUX}
    while True do
      Sleep(1000);
{$ELSE}
    ReadLn;
{$ENDIF}
  except
    on E: Exception do begin
      ExitCode := 1;
      Writeln('Callback - ', E.ClassName, ': ', E.Message, ' Exitcode = ', ExitCode.ToString);
    end;
  end;
end.
