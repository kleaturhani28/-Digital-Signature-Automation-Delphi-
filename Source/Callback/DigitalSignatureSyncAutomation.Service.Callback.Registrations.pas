unit DigitalSignatureSyncAutomation.Service.Callback.Registrations;

interface

uses
  System.IniFiles,
  System.Rtti,
  System.IOUtils,
  System.Classes,
  System.SysUtils,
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
  Spring,
  Spring.Logging,
  Spring.Logging.Loggers,
  Spring.Logging.Controller,
  Spring.Logging.Appenders,
  Fido.StatementExecutor.Intf,
  Fido.Db.Transaction.Intf,
  Fido.Db.Transaction,
  Fido.Db.Transaction.Handler.Intf,
  Fido.Logging.Appenders.PermanentFile,
  Fido.Api.Server.Intf,
  Fido.Api.Server.Brook,
  Fido.Web.Server.Resources,
  Fido.Web.Server.Intf,
  Fido.Web.Server.Interpreter.Intf,
  Fido.Http.Types,
  Fido.EventsDriven.Listener.PubSub,
  Fido.EventsDriven.Listener.Intf,
  Fido.EventsDriven.Publisher.Intf,
  Fido.EventsDriven.Publisher,
  Fido.EventsDriven.Consumer.PubSub.Intf,
  Fido.EventsDriven.Producer.Intf,
  Fido.EventsDriven.Subscriber.Intf,
  Fido.EventsDriven.Subscriber,
  Fido.Db.Migrations.Model.Intf,
  Fido.Db.Migrations.Model,
  Fido.Db.ScriptRunner.Intf,
  Fido.Db.Migrations.Repository.Intf,
  Fido.Containers,
  Fido.Redis.Client.Intf,
  Fido.Redis.Client,
  Fido.CommandLine.Intf,
  Fido.CommandLine,
  VSoft.CommandLine.Options,
  Fido.KVStore.Intf,
  Fido.Redis.KVStore,
  System.Generics.Collections,
  Redis.NetLib.INDY,
  Redis.Client,
  Redis.Commons,
  Fido.Api.Client.Consul.KVStore.V1.Intf,
  Fido.Redis.EventsDriven.Consumer.PubSub,
  Fido.Redis.EventsDriven.Producer.PubSub,
  Fido.Logging.Appenders.Console,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.UseCase.CallbackNotification.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Entities.Callback.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Domain.Repository.CallbackRequest.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Persistence.Repository.CallbackRequest,
  DigitalSignatureSyncAutomation.Service.Callback.Persistence.Gateway.Callback.Intf,
  DigitalSignatureSyncAutomation.Service.Callback.Presentation.Consumer.IDReady,
  DigitalSignatureSyncAutomation.Service.Callback.Presentation.Controller.Health,
  DigitalSignatureSyncAutomation.Service.Client.Shared.CommandLine,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Persistence.Repository.DbMigrations,
  DigitalSignatureSyncAutomation.Service.Client.Shared.Constants;

type
  DigitalSignatureSyncAutomationServiceCallbackRegistrations = record
  private
    class var
      FSubscriber: IEventsDrivenSubscriber;
  private
    class var
      KVStore: IKVStore;
    class var
      MainDatabaseParams: IShared<TStringList>;
  public
    a: IKVStoreGetResponseItem;
    class procedure RegisterCommandLine(const Container: TContainer); static;
    class procedure Register(const Container: TContainer; const IniFile: TMemIniFile); static;
  end;

implementation

{ DigitalSignatureSyncAutomationServiceCallbackRegistrations }

class procedure DigitalSignatureSyncAutomationServiceCallbackRegistrations.Register(
    const Container: TContainer;
    const IniFile: TMemIniFile
);
var
  MainDatabaseParams: IShared<TStringList>;
begin

  begin
    // Redis
    Container.RegisterType<IRedisClient>(
        function: IRedisClient
        begin
          repeat
            try
              Container.Resolve<ILogger>.Info('Redis check...');
              Result :=
                  TRedisClient.Create(
                      IniFile.ReadString('RedisServer', 'Address', '127.0.0.1'),
                      IniFile.ReadInteger('RedisServer', 'Port', 6379)
                  );
              Result.Connect;
              Container.Resolve<ILogger>.Info('Redis ready');
              Break;
            except
              on E: Exception do begin
                Container.Resolve<ILogger>.Error('Redis not ready... ', E);
                Sleep(1000);
              end;
            end;
          until false;
        end
    );
    Container.RegisterType<IFidoRedisClient, TFidoRedisClient>;
    Container.RegisterFactory<IFidoRedisClientFactory>;

{$IF not defined(CONSUL)}
    Container.RegisterType<IKVStore>(
        function: IKVStore
        begin
          Result :=
              TRedisKVStore
                  .Create(Container.Resolve<IFidoRedisClient>, 'DigitalSignatureSyncAutomation.Service.Callback.');
        end
    );
{$ENDIF}

    // Logging
    Container.RegisterType<ILogAppender>(
        function: ILogAppender
        var
          LogFile: string;
        begin
          LogFile := IniFile.ReadString('Logging', 'Filename', '');
          if LogFile.Trim.IsEmpty then
            LogFile := Container.Resolve<IConfigOptions>.LogFileName;
          if not TFile.Exists(LogFile) then
            LogFile := Container.Resolve<IConfigOptions>.LogFileName;
          Result := TPermanentFileLogAppender.Create(LogFile);
        end,
        'log.file.appender'
    );

    Container.RegisterType<ILogAppender>(
        function: ILogAppender begin Result := TConsoleLogAppender.Create; end,
        'log.console.appender'
    );

    Container
        .RegisterType<ILogger>(
            function: ILogger
            begin
              Result :=
                  TLogger.Create(
                      TLoggerController.Create(
                          [
                              Container.Resolve<ILogAppender>('log.file.appender'),
                              Container.Resolve<ILogAppender>('log.console.appender')
                          ]
                      )
                  );
            end)
        .AsSingleton;

    Container.Build;
    KVStore := Container.Resolve<IKVStore>;

    // Brook Webserver
    Container.RegisterType<IWebServer, TResourceWebServer>;
    Container.Build;

    Container.RegisterType<IApiServer>(
        function: IApiServer
        begin
          Result :=
              TBrookApiServer.Create(
                  IniFile.ReadInteger('WebServer', 'Port', 8812),
                  IniFile.ReadInteger('WebServer', 'MaxConnections', 0),
                  False,
                  IniFile.ReadInteger('WebServer', 'ConnectionsPool', 50),
                  mtJson,
                  TSSLCertData.CreateEmpty
              );

          Result.SetWebServer(
              Container.Resolve<IWebServer>([TNamedValue.From<TArray<IWebServerInterpreter>>([], 'Interpreters')])
          );
        end
    );

    // Redis Pub\Sub
    Container.RegisterType<IPubSubEventsDrivenConsumer<string>, TRedisPubSubEventsDrivenConsumer>;
    Container.RegisterFactory<IPubSubEventsDrivenConsumerFactory<string>>;
    Container.RegisterType<IEventsDrivenProducer<string>, TRedisPubSubEventsDrivenProducer>;
    Container.RegisterFactory<IEventsDrivenProducerFactory<string>>;
    Container.RegisterType<IEventsDrivenListener, TPubSubEventsDrivenListener<string>>;
    Container.RegisterType<IEventsDrivenPublisher<string>, TEventsDrivenPublisher<string>>;
    Container.RegisterType<IEventsDrivenSubscriber, TEventsDrivenSubscriber>;

    // Database
    MainDatabaseParams := Shared.Make<TStringList>(TStringList.Create);
    MainDatabaseParams.Text := KVStore.Get('database.main').Value.Trim;
    Writeln('DB conenction params:' + sLineBreak + MainDatabaseParams.Text);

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

    // Migrations
    Container.RegisterType<IDatabaseScriptRunner, TFireDacDatabaseScriptRunner>;
    Container.RegisterType<IDatabaseMigrationsRepository>(
        function: IDatabaseMigrationsRepository
        begin
          Result :=
              TDatabaseMigrationsRepository
                  .Create(Container.Resolve<TFireDacConnections>, 'DigitalSignatureAutomation.db');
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

    // Controllers
    Container.RegisterType<THealthApiServerController>;

    // Usecases
    Container.RegisterType<ICallbackNotificationUseCase, TCallbackNotificationUseCase>;

    // Repositories
    Container.RegisterType<ICallbackRequestRepository, TCallbackRequestRepository>;

    // Gateways DB
    Containers.RegisterVirtualQuery<ICallbackEntityDTO, ICallbackEntityDocByIDQuery>(Container);

    // Entities
    Container.RegisterType<ICallbackEntity, TCallbackEntity>;

    // Consumers
    Container.RegisterType<TCallbackVariableIDReadyConsumer>;

    Container.Build;
    FSubscriber := Container.Resolve<IEventsDrivenSubscriber>;
    FSubscriber.RegisterConsumer(Container.Resolve<TCallbackVariableIDReadyConsumer>);

  end;
end;

class procedure DigitalSignatureSyncAutomationServiceCallbackRegistrations.RegisterCommandLine(
    const Container: TContainer
);
var
  cmd: TCommandDefinition;
  option: IOptionDefinition;
begin
  // Common options for all commands

  // Service install / uninstall
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.InstallOption,
          Constants.CommandLine.InstallOptionShort,
          'Install as a NTService',
          procedure(const VALUE: string) begin end
      );
  option.HasValue := false;
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.UnInstallOption,
          Constants.CommandLine.UnInstallOptionShort,
          'Install as a NTService',
          procedure(const VALUE: string) begin end
      );
  option.HasValue := false;

  // Inifile
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.ConfigOption,
          Constants.CommandLine.ConfigOptionShort,
          'The INI file name for common configurations',
          procedure(const VALUE: string) begin Container.Resolve<IConfigOptions>.SetIniFileName(VALUE); end
      );

  // Logfile
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.LogFile,
          Constants.CommandLine.LogFileShort,
          'The LOG file name for common logging',
          procedure(const VALUE: string) begin Container.Resolve<IConfigOptions>.SetLogFileName(VALUE); end
      );

  // RunOptions
  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.RunOption,
          Constants.CommandLine.RunOptionShort,
          'Run with GUI or as a NTService',
          procedure(const VALUE: string) begin Container.Resolve<IRunOptions>.SetRunWithGUI(True); end
      );
  option.HasValue := false;

  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.ProtocolReaderAddress,
          Constants.CommandLine.ProtocolReaderAddressShort,
          'Grab data for this address',
          procedure(const VALUE: string) begin Container.Resolve<IRunOptions>.SetProtocolReaderAddress(VALUE) end
      );
  option.HasValue := True;

  option :=
      TOptionsRegistry.RegisterOption<integer>(
          Constants.CommandLine.ProtocolReaderPort,
          Constants.CommandLine.ProtocolReaderPortShort,
          'Grab data for this port',
          procedure(const VALUE: integer) begin Container.Resolve<IRunOptions>.SetProtocolReaderPort(VALUE) end
      );
  option.HasValue := True;

  option :=
      TOptionsRegistry.RegisterOption<string>(
          Constants.CommandLine.UUIDOption,
          Constants.CommandLine.UUIDOptionShort,
          'Grab id for this document',
          procedure(const VALUE: string) begin Container.Resolve<IRunOptions>.SetUUID(VALUE) end
      );
  option.HasValue := True;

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
          procedure(const VALUE: string) begin Container.Resolve<IHelpOptions>.SetHelpCommand(VALUE); end
      );

  // Subscription
  cmd :=
      TOptionsRegistry.RegisterCommand(
          Constants.Commandline.SubscribeCommand,
          Constants.Commandline.SubscribeCommandAlias,
          'Invia evento documento pronto',
          '',
          'subscribe -url:<URL> -variable:<ID> -msg:<Messaggio>'
      );

  cmd.RegisterOption<string>(
      Constants.Commandline.EndPointUrlOption,
      Constants.Commandline.EndPointUrlOptionShort,
      'Endpoint url',
      procedure(const Value: string) begin Container.Resolve<ISubscribeOptions>.SetEndPointUrl(Value); end
  );

  cmd.RegisterOption<string>(
      Constants.Commandline.VariableOption,
      Constants.Commandline.VariableOptionShort,
      'Variable',
      procedure(const Value: string) begin Container.Resolve<ISubscribeOptions>.SetVariable(Value); end
  );

  cmd.RegisterOption<string>(
      Constants.Commandline.MessageOption,
      Constants.Commandline.MessageOptionShort,
      'Message',
      procedure(const Value: string) begin Container.Resolve<ISubscribeOptions>.SetMessage(Value); end
  );

  cmd.RegisterOption<string>(
      Constants.Commandline.UUIDOption,
      Constants.Commandline.UUIDOptionShort,
      'UUID',
      procedure(const Value: string) begin Container.Resolve<ISubscribeOptions>.SetUUID(Value); end
  );

  Container.RegisterType<IConfigOptions, TConfigOptions>.AsSingleton;
  Container.RegisterType<IHelpOptions, THelpOptions>.AsSingleton;
  Container.RegisterType<IRunOptions, TRunOptions>.AsSingleton;
  Container.RegisterType<ISubscribeOptions, TSubscribeOptions>.AsSingleton;

  Container.RegisterType<IFidoCommandLine, TFidoCommandLine>.AsSingleton;

  // Must be built for reading the commandline!
  Container.Build;

end;

end.
