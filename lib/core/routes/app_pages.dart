// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
// import 'package:hudhud/domain/entities/message.dart';
// import 'package:hudhud/features/chat/presentation/bindings/chat_binding.dart';
// import 'package:hudhud/features/home/data/ChatModel.dart';
// import 'package:hudhud/features/on_boarding/presentation/view/onborading_view.dart';
// import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
// import 'package:hudhud/features/auth/presentation/view/signup_view.dart';
// import 'package:hudhud/features/home/presentation/view/home_view.dart';
// import 'package:hudhud/features/home/presentation/view/main_view.dart';
// import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
// import 'package:hudhud/features/search/presentation/view/search_view.dart';
// import 'package:hudhud/features/search/presentation/bindings/search_binding.dart';
// import 'package:hudhud/features/setting/presentation/views/account_view.dart';
// import 'package:hudhud/features/profile/presentation/view/profile_view.dart';
// import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
// import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';
// import 'package:hudhud/features/auth/presentation/view/otp_verification_view.dart';
// import 'package:hudhud/features/group/new_group_view.dart';
// import 'package:hudhud/features/channel/new_channel_view.dart';
// import 'package:hudhud/features/contact/new_contact_view.dart';
// import 'package:hudhud/features/setting/presentation/views/privacy_and_security_view.dart';
// import 'package:hudhud/features/setting/presentation/views/about_view.dart';

// class AppPages {
//   static final pages = [
//     GetPage(name: OnBoardingView.routeName, page: () => const OnBoardingView()),
//     GetPage(name: SignupView.routeName, page: () => const SignupView()),
//     GetPage(name: SigninView.routeName, page: () => const SigninView()),
//     GetPage(name: MainView.routeName, page: () => const MainView()),
//     GetPage(name: HomeView.routeName, page: () => const HomeView()),
//     GetPage(
//   name: ChatView.routeName,
//   page: () {
//     final args = Get.arguments as Map;
//     final chatModel = args['chatModel'] as ChatModel;
//     final chatMessageEntity = args['chatMessageEntity'] as MessageEntity?;
//     return ChatView(
//       chatModel: chatModel,
//       chatMessageEntity: chatMessageEntity,
//     );
//   },
//   binding: ChatBinding(),
// ),


//     GetPage(
//       name: SearchView.routeName,
//       page: () => const SearchView(),
//       binding: SearchBinding(),
//     ),
//     GetPage(name: AccountView.routeName, page: () => const AccountView()),
//     GetPage(name: ProfileView.routeName, page: () => const ProfileView()),
//     GetPage(name: VoiceCallView.routeName, page: () => const VoiceCallView()),
//     GetPage(name: VideoCallView.routeName, page: () => const VideoCallView()),
//     GetPage(name: NewChannelView.routeName, page: () => NewChannelView()),
//     GetPage(name: NewContactView.routeName, page: () => NewContactView()),
//     GetPage(name: NewGroupView.routeName, page: () => NewGroupView()),
//     GetPage(
//       name: OtpVerificationView.routeName,
//       page: () => const OtpVerificationView(email: ''),
//     ),
//     GetPage(
//       name: PrivacyAndSecurityView.routeName,
//       page: () => const PrivacyAndSecurityView(),
//     ),
//     GetPage(name: AboutView.routeName, page: () => const AboutView()),
//   ];
// }






// // lib/core/routes/app_pages.dart
// import 'package:get/get.dart';
// import 'package:hudhud/domain/entities/message.dart';
// import 'package:hudhud/features/chat/presentation/bindings/chat_binding.dart';
// import 'package:hudhud/features/home/data/chat_model.dart';
// import 'package:hudhud/features/on_boarding/presentation/view/onborading_view.dart';
// import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
// import 'package:hudhud/features/auth/presentation/view/signup_view.dart';
// import 'package:hudhud/features/home/presentation/view/home_view.dart';
// import 'package:hudhud/features/home/presentation/view/main_view.dart';
// import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
// import 'package:hudhud/features/search/presentation/view/search_view.dart';
// import 'package:hudhud/features/search/presentation/bindings/search_binding.dart';
// import 'package:hudhud/features/setting/presentation/views/account_view.dart';
// import 'package:hudhud/features/profile/presentation/view/profile_view.dart';
// import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
// import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';
// import 'package:hudhud/features/auth/presentation/view/otp_verification_view.dart';
// import 'package:hudhud/features/group/new_group_view.dart';
// import 'package:hudhud/features/channel/new_channel_view.dart';
// import 'package:hudhud/features/contact/new_contact_view.dart';
// import 'package:hudhud/features/setting/presentation/views/privacy_and_security_view.dart';
// import 'package:hudhud/features/setting/presentation/views/about_view.dart';
// // ✅ إضافة استيراد HomeBinding
// import 'package:hudhud/features/home/presentation/bindings/home_binding.dart';

// class AppPages {
//   static final pages = [
//     GetPage(name: OnBoardingView.routeName, page: () => const OnBoardingView()),
//     GetPage(name: SignupView.routeName, page: () => const SignupView()),
//     GetPage(name: SigninView.routeName, page: () => const SigninView()),
//     GetPage(name: MainView.routeName, page: () => const MainView()),
    
//     // ✅ ربط الـ Binding بصفحة HomeView
//     GetPage(
//       name: HomeView.routeName, 
//       page: () => const HomeView(),
//       binding: HomeBinding(), 
//     ),

//     GetPage(
//       name: ChatView.routeName,
//       page: () {
//         // ✅ الحل: التحقق من نوع arguments قبل التحويل
//         final args = Get.arguments;
//         ChatModel chatModel;
//         MessageEntity? chatMessageEntity;

//         if (args is ChatModel) {
//           // الحالة 1: تم تمرير ChatModel مباشرة (مثل الضغط على الشات من القائمة)
//           chatModel = args;
//         } else if (args is Map) {
//           // الحالة 2: تم تمرير Map يحتوي على البيانات (مثلما كان في الكود السابق)
//           chatModel = args['chatModel'];
//           chatMessageEntity = args['chatMessageEntity'];
//         } else {
//           // حالة افتراضية لتجنب الانهيار (اختياري)
//           chatModel = ChatModel(
//             name: 'Unknown', 
//             message: '', 
//             time: '', 
//             profileImage: ''
//           ); 
//         }

//         return ChatView(
//           chatModel: chatModel,
//           chatMessageEntity: chatMessageEntity,
//         );
//       },
//       binding: ChatBinding(),
//     ),

//     GetPage(
//       name: SearchView.routeName,
//       page: () => const SearchView(),
//       binding: SearchBinding(),
//     ),
//     GetPage(name: AccountView.routeName, page: () => const AccountView()),
//     GetPage(name: ProfileView.routeName, page: () => const ProfileView()),
//     GetPage(name: VoiceCallView.routeName, page: () => const VoiceCallView()),
//     GetPage(name: VideoCallView.routeName, page: () => const VideoCallView()),
//     GetPage(name: NewChannelView.routeName, page: () => NewChannelView()),
//     GetPage(name: NewContactView.routeName, page: () => NewContactView()),
//     GetPage(name: NewGroupView.routeName, page: () => NewGroupView()),
//     GetPage(
//       name: OtpVerificationView.routeName,
//       page: () => const OtpVerificationView(email: ''),
//     ),
//     GetPage(
//       name: PrivacyAndSecurityView.routeName,
//       page: () => const PrivacyAndSecurityView(),
//     ),
//     GetPage(name: AboutView.routeName, page: () => const AboutView()),
//   ];
// }












// lib/core/routes/app_pages.dart
//
// IMPORTANT: Also fix pubspec.yaml — move 'get' and 'get_storage' from
// dev_dependencies into dependencies:
//
//   dependencies:
//     get: ^4.7.2
//     get_storage: ^2.1.1
//     ... (rest of your dependencies)
//
// Then run: flutter pub get

import 'package:get/get.dart';
import 'package:hudhud/domain/entities/message.dart';
import 'package:hudhud/features/call/presentation/views/ringing_screen.dart';
import 'package:hudhud/features/chat/presentation/bindings/chat_binding.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/features/on_boarding/presentation/view/onborading_view.dart';
import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
import 'package:hudhud/features/auth/presentation/view/signup_view.dart';
import 'package:hudhud/features/home/presentation/view/home_view.dart';
import 'package:hudhud/features/home/presentation/view/main_view.dart';
import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
import 'package:hudhud/features/search/presentation/view/search_view.dart';
import 'package:hudhud/features/search/presentation/bindings/search_binding.dart';
import 'package:hudhud/features/setting/presentation/views/account_view.dart';
import 'package:hudhud/features/profile/presentation/view/profile_view.dart';
import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';
import 'package:hudhud/features/auth/presentation/view/otp_verification_view.dart';
import 'package:hudhud/features/group/new_group_view.dart';
import 'package:hudhud/features/channel/new_channel_view.dart';
import 'package:hudhud/features/contact/new_contact_view.dart';
import 'package:hudhud/features/setting/presentation/views/privacy_and_security_view.dart';
import 'package:hudhud/features/setting/presentation/views/about_view.dart';
import 'package:hudhud/features/home/presentation/bindings/home_binding.dart';

class AppPages {
  static final pages = [
    GetPage(name: OnBoardingView.routeName, page: () => const OnBoardingView()),
    GetPage(name: SignupView.routeName, page: () => const SignupView()),
    GetPage(name: SigninView.routeName, page: () => const SigninView()),
    GetPage(name: MainView.routeName, page: () => const MainView()),
    GetPage(
      name: HomeView.routeName,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: ChatView.routeName,
      page: () {
        final args = Get.arguments;
        ChatModel chatModel;
        MessageEntity? chatMessageEntity;

        if (args is ChatModel) {
          chatModel = args;
        } else if (args is Map) {
          chatModel = args['chatModel'];
          chatMessageEntity = args['chatMessageEntity'];
        } else {
          chatModel = ChatModel(
            name: 'Unknown',
            message: '',
            time: '',
            profileImage: '',
          );
        }

        return ChatView(
          chatModel: chatModel,
          chatMessageEntity: chatMessageEntity,
        );
      },
      binding: ChatBinding(),
    ),
    GetPage(
      name: SearchView.routeName,
      page: () => const SearchView(),
      binding: SearchBinding(),
    ),
    GetPage(name: AccountView.routeName, page: () => const AccountView()),
    GetPage(name: ProfileView.routeName, page: () => const ProfileView()),
    GetPage(name: VoiceCallView.routeName, page: () => const VoiceCallView()),
    GetPage(name: VideoCallView.routeName, page: () => const VideoCallView()),

    // ✅ NEW: Ringing screen route
    GetPage(name: RingingScreen.routeName, page: () => const RingingScreen()),

    GetPage(name: NewChannelView.routeName, page: () => NewChannelView()),
    GetPage(name: NewContactView.routeName, page: () => NewContactView()),
    GetPage(name: NewGroupView.routeName, page: () => NewGroupView()),
    GetPage(
      name: OtpVerificationView.routeName,
      page: () => const OtpVerificationView(email: ''),
    ),
    GetPage(
      name: PrivacyAndSecurityView.routeName,
      page: () => const PrivacyAndSecurityView(),
    ),
    GetPage(name: AboutView.routeName, page: () => const AboutView()),
  ];
}