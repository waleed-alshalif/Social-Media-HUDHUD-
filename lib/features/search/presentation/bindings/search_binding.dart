// import 'package:get/get.dart';
// import 'package:hudhud/controllers/search_controller.dart';
// import 'package:hudhud/data/datasources/user_remote_data_source.dart';
// import 'package:hudhud/core/server_config.dart';

// class SearchBinding extends Bindings {
//   @override
//   void dependencies() {
//     final remoteDataSource = UserRemoteDataSource(); 
//     Get.put(SearchControllers(remoteDataSource: remoteDataSource));
//   }
// }








import 'package:get/get.dart';
import 'package:http/http.dart' as http; // ✅ ضروري لإنشاء Client
import 'package:hudhud/controllers/search_controller.dart';
import 'package:hudhud/data/datasources/user_remote_data_source.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    // ✅ الحل: نمرر remoteDataSource لأن الكونترولر يطلبه الآن
    Get.lazyPut(() => SearchControllers(
      remoteDataSource: UserRemoteDataSource(
        client: http.Client(),
      ),
    ));
  }
}