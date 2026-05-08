
// import 'package:flutter/material.dart';
// import 'package:hudhud/features/profile/presentation/view/widgets/other_preson_profile_view_body.dart';

// class OtherPersonProfileView extends StatelessWidget {
//   const OtherPersonProfileView({super.key});
// static const routeName = 'other_profile';
//   @override
//   Widget build(BuildContext context) {
//      return Scaffold(body: SafeArea(child: OtherPersonProfileViewBody()));
//   }
//   }



import 'package:flutter/material.dart';
import 'package:hudhud/features/home/data/chat_model.dart'; // ✅ تأكد من استيراد المودل
import 'package:hudhud/features/profile/presentation/view/widgets/other_preson_profile_view_body.dart';

class OtherPersonProfileView extends StatelessWidget {
  const OtherPersonProfileView({super.key});
  static const routeName = 'other_profile';

  @override
  Widget build(BuildContext context) {
    // ✅ استقبال البيانات المرسلة من Navigator
    final chatModel = ModalRoute.of(context)!.settings.arguments as ChatModel;

    return Scaffold(
      body: SafeArea(
        // ✅ تمرير البيانات إلى الـ Body
        child: OtherPersonProfileViewBody(chat: chatModel), 
      ),
    );
  }
}