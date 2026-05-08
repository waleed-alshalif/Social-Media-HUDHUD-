

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'package:hudhud/controllers/search_controller.dart';
// import 'package:hudhud/data/datasources/user_remote_data_source.dart';
// import 'package:hudhud/features/search/presentation/view/widgets/search_view_body.dart';

// class SearchView extends StatelessWidget {
//   const SearchView({super.key});
//   static const routeName = '/search_view';

//   @override
//   Widget build(BuildContext context) {
//     Get.put(SearchControllers(remoteDataSource: UserRemoteDataSource(client: http.Client())));
//     // Get.put(SearchControllers(remoteDataSource: UserRemoteDataSource()));

//     return const Scaffold(
//       body: SafeArea(child: SearchViewBody()),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:hudhud/features/search/presentation/view/widgets/search_view_body.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key});
  static const routeName = '/search_view';

  @override
  Widget build(BuildContext context) {
    // ❌ احذف هذا السطر، لأن SearchBinding قام بهذا العمل بالفعل
    // Get.put(SearchControllers(remoteDataSource: UserRemoteDataSource(client: http.Client())));

    return const Scaffold(
      body: SafeArea(child: SearchViewBody()),
    );
  }
}