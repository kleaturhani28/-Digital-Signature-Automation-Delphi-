unit DigitalSignatureSyncAutomation.Service.Client.Registrations;

interface

uses
  Spring.Container,
  IniFiles,
  Classes,
  Spring,
  Spring.Logging,
  Spring.Logging.Controller,
  IOUtils,
  Fido.Logging.Appenders.PermanentFile,
  Spring.Logging.Loggers,
  Fido.Db.Connections.FireDac,
  Fido.Db.Connections.FireDac.PerThread,
  Fido.StatementExecutor.Intf,
  Fido.Db.Transaction.Intf,
  Fido.Db.Transaction,
  Fido.Db.Transaction.Handler.Intf,
  Fido.Db.Transaction.Handler.FireDac,
  Fido.Db.StatementExecutor.FireDac,
  Fido.Db.ScriptRunner.Intf,
  Fido.Db.ScriptRunner.FireDac,
  Fido.Db.Migrations.Repository.Intf,
  Fido.Db.Migrations.Model,
  Fido.Db.Migrations.Model.Intf,
  Fido.EventsDriven.Broker.PubSub.Intf,
  Fido.Memory.EventsDriven.Broker.PubSub,
  Fido.EventsDriven.Consumer.PubSub.Intf,
  Fido.Memory.EventsDriven.Consumer.PubSub,
  Fido.EventsDriven.Producer.Intf,
  Fido.Memory.EventsDriven.Producer.PubSub,
  Fido.EventsDriven.Listener.Intf,
  Fido.EventsDriven.Listener.PubSub,
  Fido.EventsDriven.Publisher.Intf,
  Fido.EventsDriven.Publisher,
  Fido.EventsDriven.Subscriber.Intf,
  Fido.EventsDriven.Subscriber,
  Fido.Web.Server.Intf,
  Fido.Web.Server.Resources,
  Fido.Api.Server.Intf,
  Fido.Api.Server.Indy,
  VSoft.CommandLine.Options,
  Fido.Api.Server.Consul.Resource.Attributes,
  Fido.Registration,
  FireDac.Stan.Def,
  FireDac.Phys.SQLite,
  Fido.CommandLine.Intf,
  Fido.Consul.DI.Registration,
  Fido.CommandLine,
  Fido.Api.Server.Consul,
  Fido.Http.Types,
  Fido.Containers,
  Fido.Consul.Service.Intf,
  System.SysUtils,
  Fido.Web.Server.Interpreter.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Utils,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.Repository.DbMigrations,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Types,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.WriteLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.StartAsyncSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.ReachRunMaxLimit.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.LoopPDFFileSignatureExecution.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.DownloadSignedPDFFile.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi,
  DigitalSignatureSyncAutomation.Service.Client.Domain.UseCase.CallArchiveServiceApi.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.PDFFileSignature.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.ArchiveService,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Entity.ArchiveService.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureSignerService.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Domain.Repository.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureSignerService,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequestsLog,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Repository.SignatureJobRequests,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureSignerService.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequestsLog.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Persistence.Gateway.SignatureJobRequests.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.View.Main.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.ViewModel.Main.Intf,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Health,
  DigitalSignatureSyncAutomation.Service.Client.Presentation.Controller.Callback;

type
  DigitalSignatureSyncAutomationServiceClientRegistrations = record
  public
    class procedure RegisterCommandLine(const Container: TContainer); static;
    class procedure Register(const Container: TContainer; const FileIni: TMemIniFile); static;
  end;

implementation

{ DigitalSignatureSyncAutomationServiceClientRegistrations }

class procedure DigitalSignatureSyncAutomationServiceClientRegistrations.Register(
    const Container: TContainer;
    const FileIni: TMemIniFile
);
var
  MainDatabaseParams: IShared<TStringList>;
begin
  Container.RegisterInstance<TMemIniFile>(FileIni);

  // Logging
  Container.RegisterType<ILogAppender>(
      function: ILogAppender
      var
        LogFile: string;
      begin
        LogFile := FileIni.ReadString('Log', 'Filename', Container.Resolve<IConfigOptions>.LogFileName);
        if not TFile.Exists(LogFile) then
          LogFile := Container.Resolve<IConfigOptions>.LogFileName;
        Result := TPermanentFileLogAppender.Create(LogFile);
      end
  );

  Container
      .RegisterType<ILogger>(
          function: ILogger
          begin
            Result := TLogger.Create(TLoggerController.Create([Container.Resolve<ILogAppender>]));
          end)
      .AsSingleton;

  // IndyApiServer
  Container.RegisterType<IWebServer, TResourceWebServer>;
  Container.Build;

  Container.RegisterType<IApiServer>(
      function: IApiServer
      begin
        Result :=
            TIndyApiServer.Create(
                FileIni.ReadInteger('WebServer', 'Port', 10123),
                FileIni.ReadInteger('WebServer', 'MaxConnections', 0),
                TSSLCertData.CreateEmpty
            );

        Result.SetWebServer(
            Container.Resolve<IWebServer>([TNamedValue.From<TArray<IWebServerInterpreter>>([], 'Interpreters')])
        );
      end
  );

  // Database
  MainDatabaseParams := Shared.Make<TStringList>(TStringList.Create);

  FileIni.ReadSectionValues('Database_SQLITE', MainDatabaseParams);

  Container
      .RegisterType<TFireDacConnections>(
          function: TFireDacConnections begin Result := TFireDacPerThreadConnections.Create(MainDatabaseParams); end)
      .AsSingleton;

  Container.RegisterType<IStatementExecutor>(
      function: IStatementExecutor
      begin
        Result := TFireDacStatementExecutor.Create(Container.Resolve<TFireDacConnections>);
      end
  );

  Container.RegisterType<ITransaction, TTransaction>;
  Container.RegisterType<ITransactionHandler, TFireDacTransactionHandler>;

  // Migrations
  Container.RegisterType<IDatabaseScriptRunner, TFireDacDatabaseScriptRunner>;
  Container.RegisterType<IDatabaseMigrationsRepository>(
      function: IDatabaseMigrationsRepository
      begin
        Result := TDatabaseMigrationsRepository.Create(Container.Resolve<TFireDacConnections>, 'DigitalSignatureAutomation.db');
      end
  );
  Container.RegisterType<IDatabaseMigrationsModel>(
      function: IDatabaseMigrationsModel
      begin
        Result :=
            TDatabaseMigrationsModel.Create(
                Container.Resolve<IDatabaseScriptRunner>,
                Container.Resolve<IDatabaseMigrationsRepository>,
                TPath.Combine(TPath.GetLibraryPath, 'DbMigrations')
            );
      end
  );

  // Presentation
  Container.RegisterType<IMainView, TMainView>;
  Container.RegisterType<IMainViewModel, TMainViewModel>;

  // Controllers
  Container.RegisterType<TCallbackApiServerController>;
  Container.RegisterType<THealthApiServerController>;

  // Usecases
  Container.RegisterType<ICallArchiveServiceApiUseCase, TCallArchiveServiceApiUseCase>;
  Container.RegisterType<IDownloadSignedPDFFileUseCase, TDownloadSignedPDFFileUseCase>;
  Container.RegisterType<ILoopPDFFileSignatureExecutionUseCase, TLoopPDFFileSignatureExecutionUseCase>;
  Container.RegisterType<IReachRunMaxLimitUseCase, TReachRunMaxLimitUseCase>;
  Container.RegisterType<IStartAsyncSignatureUseCase, TStartAsyncSignatureUseCase>;
  Container.RegisterType<IWriteLogUseCase, TWriteLogUseCase>;
  // Container.RegisterType<IHandleSignatureCallbackUseCase, THandleSignatureCallbackUseCase>;

  // Repositories
  Container.RegisterType<ISignatureJobRequestsRepository, TSignatureJobRequestsRepository>;
  Container.RegisterType<ISignatureJobRequestsLogRepository, TSignatureJobRequestsLogRepository>;
  Container.RegisterType<ISignatureSignerServiceRepository, TSignatureSignerServiceRepository>;
  //  Container.RegisterType<IAdiutoAPIRepository, TAdiutoAPIRepository>;
  //  Container.RegisterType<IAdiutoRepository, TAdiutoRepository>;

  // Gateways
  //  Container.RegisterType<IAdiutoDocGetFieldsAndValuesQuery, TAdiutoDocGetFieldsAndValuesQuery>;
  //  Container.RegisterType<IAdiutoAPILoginCommand, TAdiutoAPILoginCommand>;
  //  Container.RegisterType<IAdiutoAPIInsertCommand, TAdiutoAPIInsertCommand>;

  Containers.RegisterVirtualQuery<ISignatureJobRequestsDTO, ISignatureJobRequestsListQuery>(Container);
  Containers.RegisterVirtualQuery<ISignatureJobRequestsDTO, IPDFByIdQuery>(Container);
  //  Containers.RegisterVirtualQuery<ISignatureJobRequestsDTO, IPDFByExternalIdQuery>(Container);
  Containers.RegisterVirtualStatement<ISignatureJobRequestsUpdateCommand>(Container);
  Containers.RegisterVirtualStatement<IInsertSignatureJobRequestsLogCommand>(Container);
  Containers.RegisterVirtualStatement<ISignatureJobRequestsLogLastIdQuery>(Container);

  Container
      .RegisterType<ICreateSignatureDocumensoSiteDevelopersInsertApiConfiguration>(
          function: ICreateSignatureDocumensoSiteDevelopersInsertApiConfiguration
          begin
            Result :=
                TCreateSignatureDocumensoSiteDevelopersInsertApiConfiguration
                    .Create(FileIni.ReadString('Endpoints', 'SignaturePOST', Constants.Endpoint.UrlPOST), True, True);
          end)
      .AsSingleton;
  Containers.RegisterJSONClientApi<
      ICreateSignatureDocumensoSiteDevelopersInsertCommandApi,
      ICreateSignatureDocumensoSiteDevelopersInsertApiConfiguration
  >(Container);

  Container
      .RegisterType<ISendSignatureDocumensoSiteDevelopersInsertApiConfiguration>(
          function: ISendSignatureDocumensoSiteDevelopersInsertApiConfiguration
          begin
            Result :=
                TSendSignatureDocumensoSiteDevelopersInsertApiConfiguration
                    .Create(FileIni.ReadString('Endpoints', 'SignaturePOST', Constants.Endpoint.UrlPOST), True, True);
          end)
      .AsSingleton;
  Containers.RegisterJSONClientApi<
      ISendSignatureDocumensoSiteDevelopersInsertCommandApi,
      ISendSignatureDocumensoSiteDevelopersInsertApiConfiguration
  >(Container);

  // Entities
  Container.RegisterType<ISignatureJobRequestsLog, TSignatureJobRequestsLog>;
  Container.RegisterType<ISignatureJobRequests, TSignatureJobRequests>;
  //  Container.RegisterType<IAdiutoDoc, TAdiutoDoc>;

  //  Container.RegisterType<Func<ISignatureJobRequests>>(
  //      function: Func<ISignatureJobRequests>
  //      begin
  //        Result := function: ISignatureJobRequests begin Result := Container.Resolve<ISignatureJobRequests>; end;
  //      end
  //  );

  Container.RegisterType<IPDFFileDocumensoSignature, TPDFFileDocumensoSignature>;
  Container.RegisterType<IEnvelopeDistribute, TEnvelopeDistribute>;
  Container.RegisterType<ISignMeta, TSignMeta>;
  Container.RegisterType<ISignRecipient, TSignRecipient>;
  Container.RegisterType<ISignField, TSignField>;
  Container.RegisterType<IArchiveService, TArchiveService>;

  // Build the container
  Container.Build;
end;

class procedure DigitalSignatureSyncAutomationServiceClientRegistrations.RegisterCommandLine(
    const Container: TContainer
);
var
  cmd: TCommandDefinition;
  option: IOptionDefinition;
begin
  // Common options for all commands

  // Inifile
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.ConfigOption,
          Constants.CommandLine.ConfigOptionShort,
          'The INI file name for common configurations',
          procedure(const value: string) begin Container.Resolve<IConfigOptions>.SetIniFileName(value); end
      );

  // Logfile
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.LogFile,
          Constants.CommandLine.LogFileShort,
          'The LOG file name for common logging',
          procedure(const value: string) begin Container.Resolve<IConfigOptions>.SetLogFileName(value); end
      );

  // Help
  cmd :=
      TOptionsRegistry.RegisterCommand(
          Constants.CommandLine.HelpCommand,
          Constants.CommandLine.HelpCommandAlias,
          'get some help',
          '',
          'help [comando]'
      );
  option :=
      cmd.RegisterUnNamedOption<string>(
          '''Choose one of the following commands:''',
          'command',
          procedure(const value: string) begin Container.Resolve<IHelpOptions>.SetHelpCommand(value); end
      );

  // Run Options
  option :=
      TOptionsRegistry.RegisterOption<Integer>(
          Constants.CommandLine.RetryInterval,
          Constants.CommandLine.RetryIntervalShort,
          'The time (in seconds) between one SQL call to the next retry (Default 1 second)',
          procedure(const value: Integer) begin Container.Resolve<IRunOptions>.SetRetryInterval(value); end
      );

  option :=
      TOptionsRegistry.RegisterOption<Boolean>(
          Constants.CommandLine.CallbackServerCodeOption,
          Constants.CommandLine.CallbackServerCodeOptionShort,
          'Grab data for this callbackserver',
          procedure(const value: Boolean) begin Container.Resolve<IRunOptions>.SetCallbackServer(value) end
      );
  option.HasValue := True;

  Container.RegisterType<IConfigOptions, TConfigOptions>.AsSingleton;
  Container.RegisterType<IHelpOptions, THelpOptions>.AsSingleton;
  Container.RegisterType<IRunOptions, TRunOptions>.AsSingleton;

  Container.RegisterType<IFidoCommandLine, TFidoCommandLine>.AsSingleton;

  // Must be built for reading the commandline!
  Container.Build;
end;

end.
