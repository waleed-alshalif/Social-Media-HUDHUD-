
// import 'package:flutter/material.dart';
// import 'package:hudhud/features/auth/presentation/view/lock.dart';
// import 'package:hudhud/features/auth/presentation/view/tow_step_verfifcation.dart';
// import 'package:hudhud/features/auth/presentation/view/otp_verification_view.dart';
// import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
// import 'package:hudhud/features/auth/presentation/view/signup_view.dart';
// import 'package:hudhud/features/call/presentation/views/video_call_view.dart';
// import 'package:hudhud/features/call/presentation/views/voice_call_view.dart';
// import 'package:hudhud/features/chat/presentation/view/chat_view.dart';
// import 'package:hudhud/features/group/new_group_view.dart';
// import 'package:hudhud/features/home/data/ChatModel.dart';
// import 'package:hudhud/features/home/presentation/view/home_view.dart';
// import 'package:hudhud/features/home/presentation/view/main_view.dart';
// import 'package:hudhud/features/on_boarding/presentation/view/onborading_view.dart';
// import 'package:hudhud/features/profile/presentation/view/Other_person_profile_view.dart';
// import 'package:hudhud/features/profile/presentation/view/profile_view.dart';
// import 'package:hudhud/features/contact/new_contact_view.dart';
// import 'package:hudhud/features/channel/new_channel_view.dart';
// import 'package:hudhud/features/search/presentation/view/search_view.dart';
// import 'package:hudhud/features/setting/presentation/views/about_view.dart';
// import 'package:hudhud/features/setting/presentation/views/account_view.dart';
// import 'package:hudhud/features/setting/presentation/views/add_device_view.dart';
// import 'package:hudhud/features/setting/presentation/views/block_view.dart';
// import 'package:hudhud/features/setting/presentation/views/delet_message_view.dart';
// import 'package:hudhud/features/setting/presentation/views/deteils_account_view.dart';
// import 'package:hudhud/features/setting/presentation/views/privacy_and_security_view.dart';

// Route<dynamic> onGenerateRoutes(RouteSettings settings) {
//   switch (settings.name) {
//     case OnBoardingView.routeName:
//       return MaterialPageRoute(builder: (context) => const OnBoardingView());

//     case SignupView.routeName:
//       return MaterialPageRoute(builder: (context) => const SignupView());

//     case SigninView.routeName:
//       return MaterialPageRoute(builder: (context) => const SigninView());

//     case MainView.routeName:
//       return MaterialPageRoute(builder: (context) => const MainView());

//     case HomeView.routeName:
//       return MaterialPageRoute(builder: (context) => const HomeView());

//     case NewChannelView.routeName:
//       return MaterialPageRoute(builder: (context) => NewChannelView());
//     case NewContactView.routeName:
//       return MaterialPageRoute(builder: (context) => NewContactView());
//     case NewGroupView.routeName:
//       return MaterialPageRoute(builder: (context) => NewGroupView());

//     case OtpVerificationView.routeName:
//       final email = settings.arguments as String? ?? '';
//       return MaterialPageRoute(
//         builder: (context) =>
//             OtpVerificationView(email: email),
//       );
//     case VoiceCallView.routeName:
//       return MaterialPageRoute(builder: (context) => const VoiceCallView());
//     case VideoCallView.routeName:
//       return MaterialPageRoute(builder: (context) => const VideoCallView());
//     case ProfileView.routeName:
//       return MaterialPageRoute(builder: (context) => const ProfileView());
//     case OtherPersonProfileView.routeName:
//       return MaterialPageRoute(
//         builder: (context) => const OtherPersonProfileView(),
//       );
//     case TowStepVerfifcation.routeName:
//       return MaterialPageRoute(
//         builder: (context) => const TowStepVerfifcation(),
//       );
//     case LockView.routeName:
//       return MaterialPageRoute(builder: (context) => const LockView());
//     case BlockView.routeName:
//       return MaterialPageRoute(builder: (context) => const BlockView());
//     case AddDeviceView.routeName:
//       return MaterialPageRoute(builder: (context) => const AddDeviceView());
//     case DeletMessageView.routeName:
//       return MaterialPageRoute(builder: (context) => const DeletMessageView());
//     case DeteilsAccountView.routeName:
//       return MaterialPageRoute(
//         builder: (context) => const DeteilsAccountView(),
//       );

//     case ChatView.routeName:
//       final chat = settings.arguments as ChatModel;
//       return MaterialPageRoute(
//         builder: (context) => ChatView(chat: chat),
//         settings: settings,
//       );
//     case AboutView.routeName:
//       return MaterialPageRoute(builder: (context) => const AboutView());

//     case AccountView.routeName:
//       return MaterialPageRoute(builder: (context) => const AccountView());

//     case PrivacyAndSecurityView.routeName:
//       return MaterialPageRoute(
//         builder: (context) => const PrivacyAndSecurityView(),
//       );

//     case SearchView.routeName:
//       return MaterialPageRoute(builder: (context) => const SearchView());

//     default:
//       return MaterialPageRoute(
//         builder: (context) =>
//             const Scaffold(body: Center(child: Text('الصفحة غير موجودة'))),
//       );
//   }
// }
