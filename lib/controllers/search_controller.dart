// lib/controllers/search_controller.dart

import 'package:get/get.dart';
import 'package:hudhud/data/datasources/user_remote_data_source.dart';
import 'package:hudhud/domain/entities/user.dart';

class SearchControllers extends GetxController {
  // ✅ عدنا لاستخدام مصدر بيانات API
  final UserRemoteDataSource remoteDataSource;

  // نمرره في الـ Constructor
  SearchControllers({required this.remoteDataSource});

  RxList<UserEntity> results = <UserEntity>[].obs;
  RxBool isLoading = false.obs;

  Future<void> search(String query) async {
    if (query.isEmpty) {
      results.clear();
      return;
    }

    try {
      isLoading.value = true;
      // ✅ استدعاء دالة البحث عبر API
      final users = await remoteDataSource.searchUser(query);
      results.assignAll(users);
    } catch (e) {
      print('❌ خطأ أثناء البحث: $e');
      results.clear();
    } finally {
      isLoading.value = false;
    }
  }
}