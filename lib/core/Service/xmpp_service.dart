// import 'dart:async';
// import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;

// enum RegistrationResult { success, conflict, notSupported, error }

// class XmppService {
//   Future<bool> connect(
//     String jid,
//     String password,
//     String host,
//     int port,
//   ) async {
//     final account = xmpp.XmppAccountSettings(
//       jid,
//       jid.split('@')[0],
//       jid.split('@')[1],
//       password,
//       port,
//       host: host,
//     );
//     final connection = xmpp.Connection(account);

//     final completer = Completer<bool>();
//     late StreamSubscription subscription;

//     subscription = connection.connectionStateStream.listen((state) {
//       if (state == xmpp.XmppConnectionState.Ready) {
//         if (!completer.isCompleted) {
//           completer.complete(true);
//           subscription.cancel();
//         }
//       } else if (state == xmpp.XmppConnectionState.AuthenticationFailure ||
//           state == xmpp.XmppConnectionState.Closed) {
//         if (!completer.isCompleted) {
//           completer.complete(false);
//           subscription.cancel();
//         }
//       }
//     });

//     connection.connect();
//     return completer.future;
//   }
// }











// import 'dart:async';
// import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;

// class XmppService {
//   static final XmppService _instance = XmppService._internal();
//   factory XmppService() => _instance;
//   XmppService._internal();

//   xmpp.Connection? _connection;
//   bool _isConnected = false;

//   // ⚠️ getter للوصول إلى الـ connection
//   xmpp.Connection? get connection => _connection;

//   Future<bool> connect(
//     String jid,
//     String password,
//     String host,
//     int port,
//   ) async {
//     if (_isConnected && _connection != null) {
//       print('✅ [XMPP] Using existing connection');
//       return true;
//     }

//     print('🔐 [XMPP DEBUG] Creating new connection:');
//     print('👤 JID: $jid');
//     print('🌐 Host: $host');
//     print('🚪 Port: $port');

//     final account = xmpp.XmppAccountSettings(
//       jid,
//       jid.split('@')[0],
//       host,
//       password,
//       port,
//       host: host,
//     );

//     _connection = xmpp.Connection(account);
//     final completer = Completer<bool>();

//     final subscription = _connection!.connectionStateStream.listen((state) {
//       print('🔄 [XMPP] Connection State: $state');
      
//       if (state == xmpp.XmppConnectionState.Ready) {
//         print('✅ [XMPP] Connected successfully!');
//         _isConnected = true;
//         if (!completer.isCompleted) {
//           completer.complete(true);
//         }
//       } else if (state == xmpp.XmppConnectionState.AuthenticationFailure) {
//         print('❌ [XMPP] Authentication failed!');
//         _isConnected = false;
//         if (!completer.isCompleted) {
//           completer.complete(false);
//         }
//       } else if (state == xmpp.XmppConnectionState.Closed) {
//         print('🔒 [XMPP] Connection closed');
//         _isConnected = false;
//       }
//     });

//     _connection!.connect();
//     return completer.future;
//   }

//   void disconnect() {
//     _connection?.close();
//     _connection = null;
//     _isConnected = false;
//     print('🔒 [XMPP] Disconnected');
//   }
// }

// lib/core/Service/xmpp_service.dart
import 'dart:async';
import 'package:xmpp_stone/xmpp_stone.dart' as xmpp;

class XmppService {
  static final XmppService _instance = XmppService._internal();
  factory XmppService() => _instance;
  XmppService._internal();

  xmpp.Connection? _connection;
  bool _isConnected = false;

  xmpp.Connection? get connection => _connection;

  Future<bool> connect(
    String jid,
    String password,
    String host,
    int port,
  ) async {
    if (_isConnected && _connection != null) {
      return true;
    }

    final account = xmpp.XmppAccountSettings(
      jid,
      jid.split('@')[0],
      host,
      password,
      port,
      host: host,
    );

    _connection = xmpp.Connection(account);
    final completer = Completer<bool>();

    _connection!.connectionStateStream.listen((state) {
      if (state == xmpp.XmppConnectionState.Ready) {
        print('✅ [XMPP] Connected successfully!');
        _isConnected = true;
        
        // ✅ إضافة مهمة: إرسال الـ Presence لتفعيل استقبال الرسائل
        _sendPresence(); 

        if (!completer.isCompleted) {
          completer.complete(true);
        }
      } else if (state == xmpp.XmppConnectionState.AuthenticationFailure) {
        _isConnected = false;
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      } else if (state == xmpp.XmppConnectionState.Closed) {
        _isConnected = false;
      }
    });

    _connection!.connect();
    return completer.future;
  }

  // دالة إرسال الحضور (أنا متصل)
  void _sendPresence() {
    final presence = xmpp.PresenceStanza();
    _connection?.writeStanza(presence);
    print('✅ [XMPP] Presence sent (Online)');
  }

  void disconnect() {
    _connection?.close();
    _connection = null;
    _isConnected = false;
  }
}