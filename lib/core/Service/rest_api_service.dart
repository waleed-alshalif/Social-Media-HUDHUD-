// lib/core/Service/rest_api_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart' as xml; // أضف هذا الاستيراد
import 'package:hudhud/core/server_config.dart';

class RestApiService {
  final String baseUrl;

  RestApiService({required this.baseUrl});

  // دالة لتحليل XML
  List<Map<String, String>> _parseUsersFromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final userElements = document.findAllElements('user');

      final users = <Map<String, String>>[];

      for (final userElement in userElements) {
        final username =
            userElement.findElements('username').firstOrNull?.innerText ?? '';
        final email =
            userElement.findElements('email').firstOrNull?.innerText ?? '';

        if (username.isNotEmpty) {
          users.add({'username': username, 'email': email});
        }
      }

      return users;
    } catch (e) {
      debugPrint('Error parsing XML: $e');
      return [];
    }
  }

  // دالة التحقق من وجود المستخدم (اسم المستخدم والبريد الإلكتروني)
  Future<Map<String, dynamic>> checkUserExists({
    required String username,
    required String email,
  }) async {
    try {
      // جلب جميع المستخدمين للتحقق من البريد الإلكتروني
      final allUsersResponse = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: {'Authorization': ServerConfig.openfireApiToken},
      );

      debugPrint('Users API Response Status: ${allUsersResponse.statusCode}');
      debugPrint('Users API Response Body: ${allUsersResponse.body}');

      bool usernameExists = false;
      bool emailExists = false;

      if (allUsersResponse.statusCode == 200) {
        // تحليل XML بدلاً من JSON
        final users = _parseUsersFromXml(allUsersResponse.body);

        debugPrint('Parsed ${users.length} users from XML');

        for (final user in users) {
          final currentUsername = user['username'] ?? '';
          final currentEmail = user['email'] ?? '';

          // التحقق من اسم المستخدم (دقيق)
          if (currentUsername.toLowerCase() == username.toLowerCase()) {
            usernameExists = true;
            debugPrint('Username $username exists in system');
          }

          // التحقق من البريد الإلكتروني (دقيق)
          if (currentEmail.isNotEmpty &&
              currentEmail.toLowerCase() == email.toLowerCase()) {
            emailExists = true;
            debugPrint('Email $email exists in system');
          }

          // إذا وجدنا كليهما، نخرج من الحلقة مبكراً
          if (usernameExists && emailExists) break;
        }
      } else {
        debugPrint('Failed to fetch users: ${allUsersResponse.statusCode}');
        return {
          'exists': false,
          'error':
              'فشل في جلب بيانات المستخدمين - رمز الخطأ: ${allUsersResponse.statusCode}',
        };
      }

      // تحديد الرسالة المناسبة بناءً على النتائج
      if (usernameExists && emailExists) {
        return {
          'exists': true,
          'message': 'اسم المستخدم والبريد الإلكتروني مسجلين مسبقاً',
        };
      } else if (usernameExists) {
        return {'exists': true, 'message': 'اسم المستخدم مسجل مسبقاً'};
      } else if (emailExists) {
        return {'exists': true, 'message': 'البريد الإلكتروني مسجل مسبقاً'};
      } else {
        return {'exists': false, 'message': 'المستخدم غير مسجل'};
      }
    } catch (e) {
      debugPrint('Error in checkUserExists: $e');
      return {'exists': false, 'error': 'حدث خطأ في الاتصال: $e'};
    }
  }

  Future<Map<String, dynamic>> createUser({
    required String username,
    required String password,
    String? name,
    String? email,
  }) async {
    final targetUrl = Uri.parse('$baseUrl/users');
    debugPrint("-----------[ DEBUG: Create User Attempt ]-----------");
    debugPrint("1. عنوان الطلب: $targetUrl");

    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': ServerConfig.openfireApiToken,
      };
      debugPrint("2. ترويسة المصادقة: ${headers['Authorization']}");

      final body = jsonEncode({
        "username": username,
        "password": password,
        if (email != null && email.isNotEmpty) "email": email,
        if (name != null && name.isNotEmpty) "name": name,
      });
      debugPrint("3. محتوى الطلب المرسل: $body");

      final response = await http.post(targetUrl, headers: headers, body: body);

      final responseBody = response.body;
      debugPrint("4. رمز الحالة النهائي: ${response.statusCode}");
      debugPrint("5. محتوى الاستجابة النهائي: $responseBody");
      debugPrint("-----------[ DEBUG: END ]-----------");

      if (response.statusCode == 201) {
        return {'success': true, 'message': 'تم إنشاء الحساب بنجاح'};
      } else if (response.statusCode == 409) {
        return {'success': false, 'error': 'اسم المستخدم موجود بالفعل'};
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'error': 'المفتاح السري (Secret Key) غير صحيح أو غير مفعّل',
        };
      } else {
        return {
          'success': false,
          'error': 'فشل برمز: ${response.statusCode}. التفاصيل: $responseBody',
        };
      }
    } on SocketException {
      return {
        'success': false,
        'error':
            'تعذر الاتصال بالخادم. تأكد من أنك على نفس الشبكة وأن العنوان صحيح.',
      };
    } catch (e) {
      debugPrint("!!! حدث خطأ فادح !!!: $e");
      return {'success': false, 'error': 'حدث خطأ غير متوقع: $e'};
    }
  }

  Future<Map<String, dynamic>> loginUser({
    required String username,
    required String password,
  }) async {
    final targetUrl = Uri.parse('$baseUrl/users/$username');
    try {
      final response = await http.get(
        targetUrl,
        headers: {'Authorization': ServerConfig.openfireApiToken},
      );

      if (response.statusCode == 200) {
        // قد تكون الاستجابة XML أيضاً
        try {
          final document = xml.XmlDocument.parse(response.body);
          final passwordElement = document
              .findAllElements('password')
              .firstOrNull;
          final storedPassword = passwordElement?.innerText ?? '';

          if (storedPassword == password) {
            return {'success': true};
          } else {
            return {'success': false, 'error': 'كلمة المرور غير صحيحة'};
          }
        } catch (e) {
          // إذا فشل تحليل XML، حاول كـ JSON
          try {
            final data = jsonDecode(response.body);
            if (data['password'] == password) {
              return {'success': true};
            } else {
              return {'success': false, 'error': 'كلمة المرور غير صحيحة'};
            }
          } catch (e2) {
            return {'success': false, 'error': 'خطأ في تحليل الاستجابة'};
          }
        }
      } else {
        return {'success': false, 'error': 'المستخدم غير موجود'};
      }
    } catch (e) {
      return {'success': false, 'error': 'خطأ في الاتصال: $e'};
    }
  }

  // ─── Encryption key storage ───────────────────────────────────────────────

  /// Fetch the full user JSON (with Accept: application/json).
  Future<Map<String, dynamic>?> _getUserJson(String username) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$username'),
        headers: {
          'Authorization': ServerConfig.openfireApiToken,
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('_getUserJson error: $e');
    }
    return null;
  }

  /// Upload our X25519 public key as a user property named [enc_public_key].
  /// Preserves any existing user properties.
  Future<bool> setUserPublicKey(String username, String publicKeyBase64) async {
    try {
      final current = await _getUserJson(username);

      final List<Map<String, String>> props = [];
      if (current != null) {
        // ✅ Same fix — guard against "" or non-Map properties
        final rawProps = current['properties'];
        if (rawProps is Map) {
          final raw = rawProps['property'];
          if (raw != null) {
            final list = raw is List ? raw : [raw];
            for (final p in list) {
              if (p is Map && p['@key'] != 'enc_public_key') {
                props.add({
                  '@key': p['@key'].toString(),
                  '@value': p['@value'].toString(),
                });
              }
            }
          }
        }
      }
      props.add({'@key': 'enc_public_key', '@value': publicKeyBase64});

      final body = jsonEncode({
        'username': username,
        if (current?['name'] != null) 'name': current!['name'],
        if (current?['email'] != null) 'email': current!['email'],
        'properties': {'property': props},
      });

      final response = await http.put(
        Uri.parse('$baseUrl/users/$username'),
        headers: {
          'Authorization': ServerConfig.openfireApiToken,
          'Content-Type': 'application/json',
        },
        body: body,
      );

      debugPrint('setUserPublicKey → ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('setUserPublicKey error: $e');
      return false;
    }
  }

  /// Retrieve the [enc_public_key] property for [username].
  /// Returns null if the user has no key yet.
  Future<String?> getUserPublicKey(String username) async {
    try {
      final data = await _getUserJson(username);
      if (data == null) return null;

      // ✅ Openfire returns "" (empty String) when user has no properties
      final rawProps = data['properties'];
      if (rawProps == null || rawProps is! Map) return null;

      final raw = rawProps['property'];
      if (raw == null) return null;

      final list = raw is List ? raw : [raw];
      for (final p in list) {
        if (p is Map && p['@key'] == 'enc_public_key') {
          return p['@value'] as String?;
        }
      }
    } catch (e) {
      debugPrint('getUserPublicKey error: $e');
    }
    return null;
  }
}
