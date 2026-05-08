// // lib/data/repositories/search_repository_impl.dart
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../../domain/entities/user.dart';
// import '../../domain/repositories/search_repository.dart';

// class SearchRepositoryImpl implements SearchRepository {
//   final String apiBaseUrl;

//   SearchRepositoryImpl({required this.apiBaseUrl});

//   @override
//   Future<List<UserEntity>> searchUsers(String query) async {
//     final url = Uri.parse('$apiBaseUrl/users?search=$query');
//     final response = await http.get(url);

//     if (response.statusCode == 200) {
//       final List data = jsonDecode(response.body);
//       return data.map((e) => UserEntity.fromJson(e)).toList();
//     } else {
//       throw Exception('Failed to search users');
//     }
//   }
// }











import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/server_config.dart'; // ✅ إضافة استيراد الكونفيج
import '../../domain/entities/user.dart';
import '../../domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  // يمكنك استخدام ServerConfig مباشرة بدلاً من تمرير apiBaseUrl
  
  @override
  Future<List<UserEntity>> searchUsers(String query) async {
    // استخدام المتغير من الكونفيج لضمان توحيد المسار
    final url = Uri.parse('${ServerConfig.openfireRestApi}/users'); 
    
    print('🔍 [REPO] Searching for: $query');

    final response = await http.get(
      url,
      headers: {
        // ✅ إضافة الترويسة المطلوبة
        'Authorization': 'secret ${ServerConfig.openfireApiToken}',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final dynamic data = jsonDecode(response.body);
      List<UserEntity> users = [];

      // معالجة هيكل JSON الخاص بـ Openfire (عادة يكون { "user": [...] })
      if (data is Map && data.containsKey('user')) {
        final List list = data['user'];
        users = list.map((e) => UserEntity.fromJson(e)).toList();
      } else if (data is List) {
        users = data.map((e) => UserEntity.fromJson(e)).toList();
      }

      // فلترة النتائج
      return users.where((u) => 
        u.username.toLowerCase().contains(query.toLowerCase())
      ).toList();

    } else {
      print('❌ [REPO] Error ${response.statusCode}: ${response.body}');
      throw Exception('Failed to search users');
    }
  }
}