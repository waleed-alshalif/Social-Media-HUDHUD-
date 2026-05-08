// lib/main.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hudhud/core/Service/encryption_service.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:hudhud/core/Service/rest_api_service.dart';
import 'package:hudhud/core/Service/theme_service.dart';
import 'package:hudhud/core/Service/xmpp_service.dart';
import 'package:hudhud/core/routes/app_pages.dart';
import 'package:hudhud/core/server_config.dart';
import 'package:hudhud/features/auth/presentation/controller/auth_controller.dart';
import 'package:hudhud/features/home/presentation/view/main_view.dart';
import 'package:hudhud/features/on_boarding/presentation/view/onborading_view.dart';

import 'data/datasources/xmpp_data_source.dart';
import 'data/datasources/user_remote_data_source.dart';
import 'controllers/chat_controller.dart';
import 'controllers/search_controller.dart';
import 'controllers/incoming_call_controller.dart';


class _SelfSignedHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = _SelfSignedHttpOverrides();
  await GetStorage.init();

  final secureStorage = const FlutterSecureStorage();
  String? isLoggedIn = await secureStorage.read(key: 'is_logged_in');
  String? savedJid   = await secureStorage.read(key: 'user_jid');

  String initialRoute = OnBoardingView.routeName;

  if (isLoggedIn == 'true' && savedJid != null) {
    ServerConfig.currentUser = savedJid;
    initialRoute = MainView.routeName;
    print("🚀 Auto-Login detected for user: $savedJid");
  }

  // ── 1. Core services ──────────────────────────────────────────────────────
  final xmppService    = XmppService();
  final restApiService = RestApiService(baseUrl: ServerConfig.openfireRestApi);

  Get.put<XmppService>(xmppService, permanent: true);
  // ✅ Register RestApiService with Get so EncryptionService (and others) can find it
  Get.put<RestApiService>(restApiService, permanent: true);

  // ── 2. Encryption (needs RestApiService already registered) ───────────────
  final encryptionService = EncryptionService(restApiService: restApiService);
  Get.put<EncryptionService>(encryptionService, permanent: true);

  // ── 3. XmppDataSource (needs both xmppService + encryptionService) ────────
  final xmppDataSource = XmppDataSource(
    xmppService:       xmppService,
    encryptionService: encryptionService,   // ✅ was missing
  );
  Get.put<XmppDataSource>(xmppDataSource, permanent: true);

  // ── 4. Other controllers ──────────────────────────────────────────────────
  Get.put(ChatController(xmppService: xmppService));

  Get.lazyPut(
    () => SearchControllers(
      remoteDataSource: UserRemoteDataSource(client: http.Client()),
    ),
  );

  Get.put(IncomingCallController(), permanent: true);

  // ── 5. Auto-login: initialize encryption if already logged in ─────────────
  if (isLoggedIn == 'true' && savedJid != null) {
    final username = savedJid.split('@')[0];
    try {
      await encryptionService.initialize(username);
    } catch (e) {
      debugPrint('⚠️ Auto-login encryption init failed: $e');
    }
  }

  // ── 6. Theme + app bootstrap ──────────────────────────────────────────────
  final themeService = ThemeService();
  await themeService.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeService>(create: (_) => themeService),
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(restApiService: restApiService),
        ),
      ],
      child: HudHud(initialRoute: initialRoute),
    ),
  );
}

class InitialBinding extends Bindings {
  @override
  void dependencies() {}
}

class HudHud extends StatelessWidget {
  final String initialRoute;
  const HudHud({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return GetMaterialApp(
          theme:     ThemeData(fontFamily: 'Cairo', brightness: Brightness.light),
          darkTheme: ThemeData(fontFamily: 'Cairo', brightness: Brightness.dark),
          themeMode: themeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          locale: const Locale('ar'),
          debugShowCheckedModeBanner: false,
          initialBinding: InitialBinding(),
          initialRoute: initialRoute,
          getPages: AppPages.pages,
        );
      },
    );
  }
}