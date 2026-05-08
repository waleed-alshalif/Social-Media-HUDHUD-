// lib/features/auth/presentation/controller/auth_controller.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:hudhud/controllers/chat_controller.dart';
import 'package:hudhud/core/Service/encryption_service.dart';
import 'package:hudhud/core/Service/xmpp_service.dart';
import 'package:hudhud/core/server_config.dart';
import 'package:hudhud/features/on_boarding/presentation/view/onborading_view.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:hudhud/core/Service/rest_api_service.dart';
import 'package:hudhud/features/auth/presentation/view/otp_verification_view.dart';
import 'package:hudhud/features/auth/presentation/view/signin_view.dart';

enum AuthState { idle, loading, success, error }

class AuthController with ChangeNotifier {
  final RestApiService _restApiService;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthController({required RestApiService restApiService})
      : _restApiService = restApiService;

  AuthState _state = AuthState.idle;
  AuthState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _generatedOtp;
  String? get generatedOtp => _generatedOtp;

  String? _pendingUsername;
  String? _pendingPassword;
  String? _pendingEmail;
  String? _pendingName;                                      // ← NEW

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<Map<String, dynamic>> checkUserExists(
      String username, String email) async {
    try {
      final result = await _restApiService.checkUserExists(
          username: username, email: email);
      debugPrint('Check user exists result: $result');
      return result;
    } catch (e) {
      debugPrint('Error checking user existence: $e');
      return {'exists': false, 'error': 'فشل في التحقق من وجود المستخدم'};
    }
  }

  String _generateOtp() {
    final random = Random();
    return (1000 + random.nextInt(9000)).toString();
  }

  Future<bool> _sendOtpEmail(String toEmail, String otp) async {
    const String gmailUser = 'ebrahimalhakimi2025@gmail.com';
    const String gmailAppPassword = 'liyq mpsv grmx xwte';

    final smtpServer = gmail(gmailUser, gmailAppPassword);

    final message = Message()
      ..from = Address(gmailUser, 'HudHud App')
      ..recipients.add(toEmail)
      ..subject = 'رمز التحقق OTP'
      ..text = '''
إِنَّهُ مِنْ سُلَيْمَانَ وَإِنَّهُ بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ
مرحبا بك في تطبيق هدهد!، حيث تلتقي الأصدقاء وتبقى على اتصال دائم.
رمز التحقق الخاص بك هو: $otp''';

    try {
      await send(message, smtpServer);
      debugPrint('✅ OTP sent to $toEmail');
      return true;
    } catch (e) {
      debugPrint('❌ Failed to send OTP: $e');
      _errorMessage = 'فشل إرسال رمز التحقق';
      _setState(AuthState.error);
      return false;
    }
  }

  Future<void> signUp(
    String username,
    String password,
    BuildContext context, {
    required String email,
    required String name,                                    // ← NEW
  }) async {
    _setState(AuthState.loading);
    _errorMessage = null;

    final checkResult = await checkUserExists(username, email);

    if (checkResult['exists'] == true) {
      _errorMessage = checkResult['message'] ?? 'المستخدم مسجل مسبقاً';
      _setState(AuthState.error);
      return;
    }

    _pendingUsername = username;
    _pendingPassword = password;
    _pendingEmail    = email;
    _pendingName     = name;                                 // ← NEW

    _generatedOtp = _generateOtp();

    final sent = await _sendOtpEmail(email, _generatedOtp!);
    if (!sent) return;

    _setState(AuthState.success);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OtpVerificationView(email: email)),
    );
  }

  bool verifyOtp(String enteredOtp) => _generatedOtp == enteredOtp;

Future<void> confirmSignUpAfterOtp(BuildContext context) async {
    if (_pendingUsername != null &&
        _pendingPassword != null &&
        _pendingEmail    != null) {
      _setState(AuthState.loading);
      _errorMessage = null;

      final result = await _restApiService.createUser(
        username: _pendingUsername!,
        password: _pendingPassword!,
        email:    _pendingEmail!,
        name:     _pendingName ?? '',
      );

      if (result['success'] == true) {
        // ✅ Initialize encryption ONCE after account is confirmed on server
        try {
          await Get.find<EncryptionService>().initialize(_pendingUsername!);
        } catch (e) {
          debugPrint('⚠️ EncryptionService init: $e');
        }
        _setState(AuthState.success);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SigninView()),
        );
      } else {
        _errorMessage = result['error'];
        _setState(AuthState.error);
      }
    }
  }
  Future<void> signIn(String username, String password) async {
    _setState(AuthState.loading);
    _errorMessage = null;

    try {
      final xmppService = Get.find<XmppService>();
      xmppService.disconnect();

      final jid  = "$username@${ServerConfig.xmppDomain}";
      final host = ServerConfig.xmppHost;
      final port = ServerConfig.xmppPort;

      final connected = await xmppService.connect(jid, password, host, port);

      if (connected) {
        ServerConfig.currentUser = jid;
         // ── Initialize E2E encryption ──────────────────────────────────────
        try {
          await Get.find<EncryptionService>().initialize(username);
        } catch (e) {
          debugPrint('⚠️ EncryptionService not registered yet: $e');
        }
        await _secureStorage.write(key: 'user_jid',      value: jid);
        await _secureStorage.write(key: 'user_password', value: password);
        await _secureStorage.write(key: 'is_logged_in',  value: 'true');
        _setState(AuthState.success);
      } else {
        _errorMessage = 'اسم المستخدم أو كلمة المرور غير صحيحة';
        _setState(AuthState.error);
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء تسجيل الدخول: $e';
      _setState(AuthState.error);
    }
  }

  Future<void> logout(BuildContext context) async {
    try {
      await _secureStorage.deleteAll();

      if (Get.isRegistered<XmppService>()) {
        Get.find<XmppService>().disconnect();
      }
      if (Get.isRegistered<ChatController>()) {
        Get.find<ChatController>().clearAllData();
      }
      if (Get.isRegistered<EncryptionService>()) {
        Get.find<EncryptionService>().clearCache();
      }

      ServerConfig.currentUser = '';
      Get.offAll(() => const OnBoardingView());
    } catch (e) {
      debugPrint("Error during logout: $e");
    }
  }

  Future<String?> getStoredPassword() async =>
      await _secureStorage.read(key: 'user_password');

  void clearPendingData() {
    _pendingUsername = null;
    _pendingPassword = null;
    _pendingEmail    = null;
    _pendingName     = null;                                 // ← NEW
    _generatedOtp    = null;
    _errorMessage    = null;
  }

  @override
  void dispose() {
    clearPendingData();
    super.dispose();
  }
}