// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hudhud/controllers/search_controller.dart';
// import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
// import 'package:hudhud/features/home/data/ChatModel.dart';
// import 'package:hudhud/features/search/presentation/view/widgets/app_bar_search.dart';

// class SearchViewBody extends GetView<SearchControllers> {
//   const SearchViewBody({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const AppBarSearch(),
//         Expanded(
//           child: Obx(() {
//             if (controller.isLoading.value) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (controller.results.isEmpty) {
//               return const Center(
//                 child: Text('ابحث عن المستخدمين عبر اسم المستخدم'),
//               );
//             }

//             return ListView.builder(
//               itemCount: controller.results.length,
//               itemBuilder: (context, index) {
//                 final user = controller.results[index];
//                 return ListTile(
//                   leading: CircleAvatar(
//                     backgroundImage: NetworkImage(user.avatar),
//                   ),
//                   title: Text(user.name),
//                   subtitle: Text(user.username),
//                   onTap: () {
//                     final chat = ChatModel(
//                       name: user.name,
//                       message: '',
//                       time: DateTime.now().toString(),
//                       profileImage: user.avatar,
//                     );

//                     // Get.toNamed(ChatView.routeName, arguments: chat);
//                     Get.toNamed(
//                       ChatView.routeName,
//                       arguments: {
//                         'chatModel': chat,
//                         'chatMessageEntity':
//                             messageEntity, // ممكن تكون null بالبداية
//                       },
//                     );
//                   },
//                 );
//               },
//             );
//           }),
//         ),
//       ],
//     );
//   }
// }

// lib/features/search/presentation/view/widgets/search_view_body.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:hudhud/controllers/search_controller.dart';
import 'package:hudhud/data/datasources/user_remote_data_source.dart';
import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/features/search/presentation/view/widgets/app_bar_search.dart';

class SearchViewBody extends StatelessWidget {
  const SearchViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ الحقن الصحيح لاستخدام API
    final controller = Get.isRegistered<SearchControllers>()
        ? Get.find<SearchControllers>()
        : Get.put(
            SearchControllers(
              remoteDataSource: UserRemoteDataSource(
                client: http.Client(), // ✅ نمرر Client حقيقي
              ),
            ),
          );

    return Column(
      children: [
        const AppBarSearch(),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.results.isEmpty) {
              return const Center(
                child: Text('ابحث عن المستخدمين عبر اسم المستخدم'),
              );
            }

            return ListView.builder(
              itemCount: controller.results.length,
              itemBuilder: (context, index) {
                final user = controller.results[index];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.avatar.isNotEmpty
                        ? NetworkImage(user.avatar)
                        : null,
                    child: user.avatar.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: Text(user.name),
                  subtitle: Text(user.username),
                  onTap: () {
                    // تجهيز البيانات للانتقال للشات
                    final chatModel = ChatModel(
                      name: user.username,
                      message: '',
                      time: DateTime.now().toString(),
                      profileImage: user.avatar,
                    );

                    final messageEntity = MessageEntity(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      sender: 'currentUser', // سيتم تعديله في ChatController
                      receiver: user.username,
                      type: 'text',
                      content: TextContent(''),
                      time: DateTime.now(),
                      isSender: true,
                      status: MessageStatus.read,
                    );

                    Get.toNamed(
                      ChatView.routeName,
                      arguments: {
                        'chatModel': chatModel,
                        'chatMessageEntity': messageEntity,
                      },
                    );
                  },
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
