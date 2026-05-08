class ServerConfig {
  // static const String xmppHost = '10.0.2.2';
  // static const String xmppHost = '192.168.8.100';
  static const String xmppHost = '192.168.1.108';
  static const int xmppPort = 5222;
  //static const String xmppDomain = 'desktop-tk04lds';
  static const String xmppDomain = 'brhum'; // نفس الـ host للتجربة

  static const String openfireRestApi =
      'http://$xmppHost:9090/plugins/restapi/v1';

  static const String openfireApiToken = 'df6PnIJewlSB3ZW5';

  static const String restApiUrl = 'http://$xmppHost:9090/plugins/restapi/v1';

  static String currentUser = '';
}                                                           
