unit DigitalSignatureSyncAutomation.Service.Client.Shared.Constants;

interface

type
  Constants = record
  public
    const
      API_PREFIX = '/';

      API = '/api';

      TIMEOUT = 20000;

    type

      SubscriberTriggerParameters = record
      public
        const
          Channel = 'digitalsignaturesyncautomation.domainevents';
          EventName = 'documentready';
      end;

      Application = record
      public
        const
          AuthPassword = '%s:%s';
      end;

      Commandline = record
      public
        const
          ConfigOption = 'config';
          ConfigOptionShort = 'c';

          LogFile = 'log';
          LogFileShort = 'log';

          HelpCommand = 'help';
          HelpCommandAlias = 'h';

          RunOption = 'gui';
          RunOptionShort = 'g';

          InstallOption = 'install';
          InstallOptionShort = 'install';

          UnInstallOption = 'uninstall';
          UnInstallOptionShort = 'uninstall';

          RetryInterval = 'retryinterval';
          RetryIntervalShort = 'ri';

          ProtocolReaderAddressOption = 'pcurl';
          ProtocolReaderAddressOptionShort = 'pcu';

          SubscribeCommand = 'subscribe';
          SubscribeCommandAlias = 'sub';

          EndPointUrlOption = 'url';
          EndPointUrlOptionShort = 'url';

          VariableOption = 'variable';
          VariableOptionShort = 'var';

          ProtocolReaderAddress = 'pcurl';
          ProtocolReaderAddressShort = 'pcu';

          ProtocolReaderPort = 'pcport';
          ProtocolReaderPortShort = 'pcp';

          MessageOption = 'message';
          MessageOptionShort = 'msg';

          UUIDOption = 'uuid';
          UUIDOptionShort = 'uuid';

          CallbackServerCodeOption = 'async';
          CallbackServerCodeOptionShort = 'a';
      end;

      Endpoint = record
      public
        const
          URLPOST = 'https://app.documenso.com/api/v2';
          URLGET = 'https://app.documenso.com/api/v2';
      end;

      Callback = record
      public
        const
          UrlCallback = 'http://provaIP/callback/url';
      end;
  end;

implementation

end.
