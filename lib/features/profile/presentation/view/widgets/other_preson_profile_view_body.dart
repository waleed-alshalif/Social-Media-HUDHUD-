// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'package:hudhud/core/utils/app_images.dart';
// import 'package:hudhud/features/home/data/ChatModel.dart';
// import 'package:hudhud/features/profile/presentation/view/widgets/custom_profile_category_list.dart';

// class OtherPersonProfileViewBody extends StatelessWidget {
//   const OtherPersonProfileViewBody({super.key, required ChatModel chat});

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           const AppBarProfile(),
//           const SizedBox(height: 20),
//           Ehsaheit(maxWidth: MediaQuery.of(context).size.width),
//           const SizedBox(height: 20),
//           CustomProfileCategoryList(),
//           const SizedBox(height: 20),
//           const Media(),
//         ],
//       ),
//     );
//   }
// }

// class AppBarProfile extends StatelessWidget {
//   const AppBarProfile({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return Container(
//           width: double.infinity,
//           decoration: ShapeDecoration(
//             color: AppColors.secondaryBackground(context),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(20),
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//           ),
//           child: Column(
//             children: [DetilsAppBarProfile(maxWidth: constraints.maxWidth)],
//           ),
//         );
//       },
//     );
//   }
// }

// class DetilsAppBarProfile extends StatelessWidget {
//   final double maxWidth;

//   const DetilsAppBarProfile({super.key, required this.maxWidth});

//   @override
//   Widget build(BuildContext context) {
//     final isSmallScreen = maxWidth < 600;
//     final paddingValue = isSmallScreen ? 16.0 : 24.0;

//     return Padding(
//       padding: EdgeInsets.symmetric(
//         horizontal: paddingValue,
//         vertical: paddingValue * 1.5,
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               SvgPicture.asset(
//                 Assets.imagesQrCode,
//                 width: isSmallScreen ? 32 : 40,
//                 colorFilter: ColorFilter.mode(
//                   AppColors.iconColor(context),
//                   BlendMode.srcIn,
//                 ),
//               ),
//               SizedBox(width: 40),
//               SvgPicture.asset(
//                 Assets.imagesChatProfile,
//                 width: isSmallScreen ? 32 : 40,
//                 colorFilter: ColorFilter.mode(
//                   AppColors.iconColor(context),
//                   BlendMode.srcIn,
//                 ),
//               ),
//               Spacer(),
//               GestureDetector(
//                 onTap: () {
//                   Navigator.pop(context);
//                 },
//                 child: SvgPicture.asset(
//                   Assets.imagesChatBack,
//                   width: isSmallScreen ? 40 : 48,
//                   colorFilter: ColorFilter.mode(
//                     AppColors.iconColor(context),
//                     BlendMode.srcIn,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: isSmallScreen ? 20 : 30),
//           const EditProfile(),
//           SizedBox(height: isSmallScreen ? 30 : 50),
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: paddingValue),
//             child: Text(
//               'هنا تكتب قصة حياتك البائسة التي محد بيقراها',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: AppColors.primaryText(context),
//                 fontSize: isSmallScreen ? 14 : 16.61,
//                 fontFamily: 'Cairo',
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//           SizedBox(height: isSmallScreen ? 20 : 30),
//         ],
//       ),
//     );
//   }
// }

// class EditProfile extends StatelessWidget {
//   const EditProfile({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 600;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 40),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   'وليد الشليف',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: AppColors.primaryText(context),
//                     fontSize: isSmallScreen ? 16 : 18.19,
//                     fontFamily: 'Cairo',
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '783535689',
//                   style: TextStyle(
//                     color: AppColors.primaryText(context),
//                     fontSize: isSmallScreen ? 13 : 14.23,
//                     fontFamily: 'Cairo',
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(width: 15),
//           CircleAvatar(
//             radius: isSmallScreen ? 28 : 36,
//             backgroundColor: Colors.grey[300],
//             backgroundImage: AssetImage(Assets.imagesProfileChats),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class Ehsaheit extends StatelessWidget {
//   final double maxWidth;

//   const Ehsaheit({super.key, required this.maxWidth});

//   @override
//   Widget build(BuildContext context) {
//     final containerWidth = maxWidth * 0.9;
//     return Container(
//       width: containerWidth,
//       constraints: const BoxConstraints(maxWidth: 500),
//       padding: const EdgeInsets.all(16),
//       decoration: ShapeDecoration(
//         color: AppColors.primaryBackground(context),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//       ),
//       child: const DetilsEhsaheitList(),
//     );
//   }
// }

// class DetilsEhsaheitList extends StatelessWidget {
//   const DetilsEhsaheitList({super.key});

//   Widget buildRow(BuildContext context, String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Expanded(
//             child: Text(
//               value,
//               textAlign: TextAlign.right,
//               style: TextStyle(
//                 color: AppColors.primaryText(context),
//                 fontSize: 16,
//                 fontFamily: 'Cairo',
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Text(
//             title,
//             textAlign: TextAlign.right,
//             style: TextStyle(
//               color: AppColors.primaryText(context),
//               fontSize: 16,
//               fontFamily: 'Cairo',
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         buildRow(context, 'الرقم', '+967774694009'),
//         buildRow(context, 'اسم المستخدم', 'バカ'),
//         buildRow(context, 'الوصف', 'اي كلام مالوش داعي هنا ، اهم شي للوصف'),
//         buildRow(context, 'العمر', '10 مارس 2002 (23 سنة)'),
//         const SizedBox(height: 8),
//         const NotificationRow(),
//       ],
//     );
//   }
// }

// class NotificationRow extends StatefulWidget {
//   const NotificationRow({super.key});

//   @override
//   State<NotificationRow> createState() => _NotificationRowState();
// }

// class _NotificationRowState extends State<NotificationRow> {
//   bool isEnabled = true;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.end,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Switch(
//           value: isEnabled,
//           onChanged: (val) {
//             setState(() {
//               isEnabled = val;
//             });
//           },
//           activeColor: AppColors.primaryButton,
//           inactiveThumbColor: Colors.grey,
//         ),
//         Spacer(),
//         Text(
//           'الإشعارات',
//           style: TextStyle(
//             fontWeight: FontWeight.w700,
//             fontFamily: 'Cairo',
//             fontSize: 16,
//             color: AppColors.primaryText(context),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class Media extends StatelessWidget {
//   const Media({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GridView.builder(
//       shrinkWrap: true, // مهم عشان ياخذ حجم المحتوى فقط
//       physics: const NeverScrollableScrollPhysics(), // يمنع scroll داخلي
//       itemCount: 50,
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 6,
//         mainAxisSpacing: 8,
//         crossAxisSpacing: 8,
//         childAspectRatio: 1,
//       ),
//       itemBuilder: (context, index) {
//         return ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: SvgPicture.asset(
//             Assets.imagesPicture,
//             width: 100,
//             height: 100,
//             fit: BoxFit.cover,
//             colorFilter: ColorFilter.mode(
//               AppColors.iconColor(context),
//               BlendMode.srcIn,
//             ),
//           ),
//         );
//       },
//     );
//   }
// }





import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/features/home/data/chat_model.dart';
import 'package:hudhud/features/profile/presentation/view/widgets/custom_profile_category_list.dart';

class OtherPersonProfileViewBody extends StatelessWidget {
  final ChatModel chat; // ✅ إضافة المتغير لاستقبال البيانات

  const OtherPersonProfileViewBody({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // ✅ تمرير البيانات إلى البار العلوي
          AppBarProfile(chat: chat),
          const SizedBox(height: 20),
          // ✅ تمرير البيانات إلى قسم الإحصائيات
          Ehsaheit(maxWidth: MediaQuery.of(context).size.width, chat: chat),
          const SizedBox(height: 20),
          const CustomProfileCategoryList(),
          const SizedBox(height: 20),
          const Media(),
        ],
      ),
    );
  }
}

class AppBarProfile extends StatelessWidget {
  final ChatModel chat;
  const AppBarProfile({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          decoration: ShapeDecoration(
            color: AppColors.secondaryBackground(context),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
          ),
          child: Column(
            children: [
              DetilsAppBarProfile(maxWidth: constraints.maxWidth, chat: chat)
            ],
          ),
        );
      },
    );
  }
}

class DetilsAppBarProfile extends StatelessWidget {
  final double maxWidth;
  final ChatModel chat;

  const DetilsAppBarProfile({super.key, required this.maxWidth, required this.chat});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = maxWidth < 600;
    final paddingValue = isSmallScreen ? 16.0 : 24.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: paddingValue,
        vertical: paddingValue * 1.5,
      ),
      child: Column(
        children: [
          Row(
            children: [
              SvgPicture.asset(
                Assets.imagesQrCode,
                width: isSmallScreen ? 32 : 40,
                colorFilter: ColorFilter.mode(
                  AppColors.iconColor(context),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 40),
              SvgPicture.asset(
                Assets.imagesChatProfile,
                width: isSmallScreen ? 32 : 40,
                colorFilter: ColorFilter.mode(
                  AppColors.iconColor(context),
                  BlendMode.srcIn,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: SvgPicture.asset(
                  Assets.imagesChatBack,
                  width: isSmallScreen ? 40 : 48,
                  colorFilter: ColorFilter.mode(
                    AppColors.iconColor(context),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 20 : 30),
          // ✅ تمرير البيانات لتعديل البروفايل (العرض فقط هنا)
          EditProfile(chat: chat),
          SizedBox(height: isSmallScreen ? 30 : 50),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: paddingValue),
            child: Text(
              'هنا تكتب قصة حياتك البائسة التي محد بيقراها', // نص ثابت حالياً
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.primaryText(context),
                fontSize: isSmallScreen ? 14 : 16.61,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          SizedBox(height: isSmallScreen ? 20 : 30),
        ],
      ),
    );
  }
}

class EditProfile extends StatelessWidget {
  final ChatModel chat;
  const EditProfile({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  chat.name, // ✅ عرض الاسم الحقيقي
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.primaryText(context),
                    fontSize: isSmallScreen ? 16 : 18.19,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '+967774694009', // رقم ثابت (لأنه غير موجود في المودل حالياً)
                  style: TextStyle(
                    color: AppColors.primaryText(context),
                    fontSize: isSmallScreen ? 13 : 14.23,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          // ✅ عرض صورة البروفايل الحقيقية
          CircleAvatar(
            radius: isSmallScreen ? 28 : 36,
            backgroundColor: Colors.grey[300],
            backgroundImage: NetworkImage(chat.profileImage),
            onBackgroundImageError: (_, __) =>
                const AssetImage('assets/images/default_avatar.png'),
          ),
        ],
      ),
    );
  }
}

class Ehsaheit extends StatelessWidget {
  final double maxWidth;
  final ChatModel chat;

  const Ehsaheit({super.key, required this.maxWidth, required this.chat});

  @override
  Widget build(BuildContext context) {
    final containerWidth = maxWidth * 0.9;
    return Container(
      width: containerWidth,
      constraints: const BoxConstraints(maxWidth: 500),
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: AppColors.primaryBackground(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: DetilsEhsaheitList(chat: chat),
    );
  }
}

class DetilsEhsaheitList extends StatelessWidget {
  final ChatModel chat;
  const DetilsEhsaheitList({super.key, required this.chat});

  Widget buildRow(BuildContext context, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.primaryText(context),
                fontSize: 16,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.primaryText(context),
              fontSize: 16,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        buildRow(context, 'الرقم', '+967774694009'),
        buildRow(context, 'اسم المستخدم', chat.name), // ✅ عرض اسم المستخدم
        buildRow(context, 'الوصف', 'اي كلام مالوش داعي هنا ، اهم شي للوصف'),
        buildRow(context, 'العمر', '10 مارس 2002 (23 سنة)'),
        const SizedBox(height: 8),
        const NotificationRow(),
      ],
    );
  }
}

class NotificationRow extends StatefulWidget {
  const NotificationRow({super.key});

  @override
  State<NotificationRow> createState() => _NotificationRowState();
}

class _NotificationRowState extends State<NotificationRow> {
  bool isEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Switch(
          value: isEnabled,
          onChanged: (val) {
            setState(() {
              isEnabled = val;
            });
          },
          activeColor: AppColors.primaryButton,
          inactiveThumbColor: Colors.grey,
        ),
        const Spacer(),
        Text(
          'الإشعارات',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontFamily: 'Cairo',
            fontSize: 16,
            color: AppColors.primaryText(context),
          ),
        ),
      ],
    );
  }
}

class Media extends StatelessWidget {
  const Media({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 50,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SvgPicture.asset(
            Assets.imagesPicture,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              AppColors.iconColor(context),
              BlendMode.srcIn,
            ),
          ),
        );
      },
    );
  }
}