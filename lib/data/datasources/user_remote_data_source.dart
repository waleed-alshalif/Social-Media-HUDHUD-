// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:hudhud/core/server_config.dart';
// import '../../domain/entities/user.dart';

// class UserRemoteDataSource {
//   Future<List<UserEntity>> searchUser(String username) async {
//     final url = Uri.parse('${ServerConfig.openfireRestApi}/users?search=$username');

//     final response = await http.get(url, headers: {
//       'Authorization': ServerConfig.openfireApiToken,
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//     });

//     if (response.statusCode == 200) {
//       final jsonResponse = json.decode(response.body);

//       if (jsonResponse['users'] == null) return [];

//       final users = (jsonResponse['users'] as List)
//           .map((u) => UserEntity(
//                 username: u['username'],
//                 name: u['name'] ?? u['username'],
//                 avatar:
//                     'http://${ServerConfig.xmppHost}:9090/avatars/${u['username']}.jpg',
//               ))
//           .toList();

//       return users;
//     } else {
//       print('❌ فشل في جلب المستخدمين: ${response.statusCode} => ${response.body}');
//       throw Exception('فشل في جلب المستخدمين من السيرفر');
//     }
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hudhud/core/server_config.dart';
import 'package:hudhud/domain/entities/user.dart';

class UserRemoteDataSource {
  final http.Client client;

  UserRemoteDataSource({required this.client});

  Future<List<UserEntity>> searchUser(String query) async {
    // بناء الرابط
    final uri = Uri.parse(
      '${ServerConfig.openfireRestApi}/users?search=$query',
    );

    try {
      print('🔍 Searching via API: $uri'); // طباعة الرابط للتأكد

      final response = await client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          // ✅ إرسال المفتاح السري في الهيدر
          'Authorization': ServerConfig.openfireApiToken,
        },
      );

      if (response.statusCode == 200) {
        // فك تشفير البيانات
        final data = json.decode(response.body);
        print('✅ API Response: $data'); // طباعة النتيجة

        // Openfire يعيد القائمة عادة داخل مفتاح 'user'
        // قد نحتاج للتحقق من 'users' أيضاً كاحتياط
        List<dynamic> usersJson = [];

        if (data['user'] != null) {
          usersJson = data['user'];
        } else if (data['users'] != null) {
          usersJson = data['users'];
        }

        return usersJson.map((json) {
          return UserEntity(
            username: json['username'] ?? '',
            // الاسم قد يكون فارغاً، نستخدم اسم المستخدم بدلاً منه
            name: json['name'] ?? json['username'] ?? '',
            avatar: '',
          );
        }).toList();
      } else {
        print('❌ API Error: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ Exception during API search: $e');
      return [];
    }
  }
}


// class UserRemoteDataSource {
//   final http.Client client;

//   UserRemoteDataSource({required this.client});

//   Future<List<UserEntity>> searchUser(String query) async {
//     // Openfire REST API endpoint for users
//     // ملاحظة: Openfire REST API الأساسي قد لا يدعم ?search= بشكل مباشر
//     // لذلك سنجلب المستخدمين ونقوم بالفلترة، أو نستخدم نقطة النهاية المخصصة للبحث إذا كانت مفعلة لديك
//     final Uri url = Uri.parse('${ServerConfig.openfireRestApi}/users');

//     try {
//       print('🔍 [SEARCH] Requesting: $url');
      
//       final response = await client.get(
//         url,
//         headers: {
//           // ✅ هذا هو السطر المفقود الذي يسبب مشكلة Unauthorized
//           'Authorization': 'secret ${ServerConfig.openfireApiToken}',
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       print('📡 [SEARCH] Status Code: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         List<UserEntity> users = [];

//         // تحليل استجابة Openfire (قد تكون key: users وبداخلها قائمة user)
//         if (data is Map && data.containsKey('user')) {
//            final List userList = data['user'];
//            users = userList.map((e) => _parseUser(e)).toList();
//         } else if (data is List) {
//            users = data.map((e) => _parseUser(e)).toList();
//         }

//         // 🔍 فلترة النتائج محلياً لأن API قد يرجع الكل
//         if (query.isNotEmpty) {
//           users = users.where((u) => 
//             u.username.toLowerCase().contains(query.toLowerCase()) || 
//             (u.name ?? '').toLowerCase().contains(query.toLowerCase())
//           ).toList();
//         }

//         return users;
//       } else {
//         print('❌ [SEARCH] Error: ${response.body}');
//         throw Exception('Failed to load users: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ [SEARCH] Exception: $e');
//       return [];
//     }
//   }

//   // دالة مساعدة لتحويل JSON إلى UserEntity
//   UserEntity _parseUser(Map<String, dynamic> json) {
//     return UserEntity(
//       username: json['username'] ?? '',
//       name: json['name'],
//       // email: json['email'], 
//       avatar: '',
//       // أضف بقية الحقول حسب المودل الخاص بك
//     );
//   }
// }