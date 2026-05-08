import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;
import 'package:hudhud/controllers/search_controller.dart';
import 'package:hudhud/core/server_config.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/data/datasources/user_remote_data_source.dart';
import 'package:hudhud/features/auth/presentation/controller/auth_controller.dart';
import 'package:hudhud/features/setting/presentation/views/about_view.dart';
import 'package:hudhud/features/setting/presentation/views/account_view.dart';
import 'package:hudhud/features/setting/presentation/views/privacy_and_security_view.dart';
import 'package:provider/provider.dart';

class ProfileViewBody extends StatelessWidget {
  const ProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppBarProfile(),
        const SizedBox(height: 20),
        Expanded(child: SettingList()),
      ],
    );
  }
}

class AppBarProfile extends StatelessWidget {
  const AppBarProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          decoration: ShapeDecoration(
            color: AppColors.secondaryBackground(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [DetilsAppBarProfile(maxWidth: constraints.maxWidth)],
            ),
          ),
        );
      },
    );
  }
}

class DetilsAppBarProfile extends StatelessWidget {
  final double maxWidth;

  const DetilsAppBarProfile({super.key, required this.maxWidth});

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // SvgPicture.asset(
              //   Assets.imagesQrCode,
              //   width: isSmallScreen ? 32 : 40,
              //   colorFilter: ColorFilter.mode(
              //     AppColors.iconColor(context),
              //     BlendMode.srcIn,
              //   ),
              // ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  width: 40,
                  height: 48,
                  color: Colors.transparent,
                  child: SvgPicture.asset(
                    Assets.imagesChatBack,
                    width: isSmallScreen ? 40 : 48,
                    colorFilter: ColorFilter.mode(
                      AppColors.iconColor(context),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 20 : 30),
          const EditProfile(), // ✅ هنا سيتم عرض البيانات
          // SizedBox(height: isSmallScreen ? 30 : 50),
          // Padding(
          //   padding: EdgeInsets.symmetric(horizontal: paddingValue),
          //   child: Text(
          //     'هنا تكتب قصة حياتك البائسة التي محد بيقراها',
          //     textAlign: TextAlign.center,
          //     style: TextStyle(
          //       color: AppColors.primaryText(context),
          //       fontSize: isSmallScreen ? 14 : 16.61,
          //       fontFamily: 'Cairo',
          //       fontWeight: FontWeight.w400,
          //     ),
          //   ),
          // ),
          // SizedBox(height: isSmallScreen ? 20 : 30),
          // Ehsaheit(maxWidth: maxWidth),
        ],
      ),
    );
  }
}

class EditProfile extends StatelessWidget {
  const EditProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    // ✅ جلب بيانات المستخدم الحالي
    String fullJid = ServerConfig.currentUser;
    String username = fullJid.split('@')[0]; // أخذ الاسم فقط قبل @

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image.asset(
          //   Assets.imagesEditP,
          //   width: isSmallScreen ? 18 : 20,
          //   height: isSmallScreen ? 18 : 20,
          //   color: AppColors.iconColor(context),
          // ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  username.isNotEmpty ? username : 'مستخدم', // ✅ الاسم الحقيقي
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.primaryText(context),
                    fontSize: isSmallScreen ? 16 : 18.19,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Text(
                //   fullJid, // ✅ عرض المعرف كامل (كرقم هاتف أو ايميل)
                //   style: TextStyle(
                //     color: AppColors.primaryText(context),
                //     fontSize: isSmallScreen ? 13 : 14.23,
                //     fontFamily: 'Cairo',
                //     fontWeight: FontWeight.w400,
                //   ),
                // ),
              ],
            ),
          ),
          SizedBox(width: 15),
          ClipOval(
            child: Container(
              width: isSmallScreen ? 56 : 80,
              height: isSmallScreen ? 56 : 80,
              color: AppColors.primaryBackground(context),
              child: Transform.scale(
                scale: 1.25, // 🔁 جرب قيم بين 1.15 و 1.3 حسب رغبتك
                child: Icon(
                  Icons.account_circle,
                  size: isSmallScreen ? 56 : 80,
                  color: AppColors.primaryButton,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// class Ehsaheit extends StatelessWidget {
//   final double maxWidth;

//   const Ehsaheit({super.key, required this.maxWidth});

//   @override
//   Widget build(BuildContext context) {
//     final containerWidth = maxWidth * 0.9;
//     final isSmallScreen = maxWidth < 600;

//     return Container(
//       width: containerWidth,
//       constraints: BoxConstraints(
//         maxWidth: 500,
//         minHeight: isSmallScreen ? 120 : 150,
//       ),
//       decoration: ShapeDecoration(
//         color: AppColors.primaryBackground(context),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Text(
//               'الاحصائيات',
//               style: TextStyle(
//                 color: AppColors.primaryText(context),
//                 fontSize: isSmallScreen ? 15 : 16.61,
//                 fontFamily: 'Zhi Mang Xing',
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 12),
//             SizedBox(
//               height: isSmallScreen ? 70 : 90,
//               child: const DetilsEhsaheitList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class DetilsEhsaheitList extends StatelessWidget {
  const DetilsEhsaheitList({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = [
      {'count': '5', 'label': 'حالات'},
      {'count': '12', 'label': 'متابعين'},
      {'count': '8', 'label': 'قنوات'},
      {'count': '2', 'label': 'مجموعات'},
      {'count': '10', 'label': 'رسائل'},
      {'count': '24', 'label': 'إعجابات'},
      {'count': '3', 'label': 'تعليقات'},
    ];

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: stats.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DetilsEhsaheit(
            count: stats[index]['count']!,
            label: stats[index]['label']!,
          ),
        );
      },
    );
  }
}

class DetilsEhsaheit extends StatelessWidget {
  final String count;
  final String label;

  const DetilsEhsaheit({super.key, required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count,
            style: TextStyle(
              color: AppColors.primaryText(context),
              fontSize: isSmallScreen ? 16 : 18,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.primaryText(context),
              fontSize: isSmallScreen ? 12 : 14,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class SettingList extends StatelessWidget {
  final List<String> settings = const [
    // 'الحساب',
    // 'الإشعارات',
    // 'الخصوصية',
    // 'المظهر',
    // 'المساعدة',
    'عن التطبيق',
    'تسجيل الخروج',
  ];

  const SettingList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: settings.length,
      itemBuilder: (context, index) {
        return SettingItem(
          title: settings[index],
          onTap: () {
            switch (settings[index]) {
              case 'الحساب':
                Navigator.pushNamed(context, AccountView.routeName);
                break;
              // case 'الإشعارات':

              //   break;
              case 'الخصوصية':
                Navigator.pushNamed(context, PrivacyAndSecurityView.routeName);
                break;
              case 'المظهر':
                break;
              case 'المساعدة':
                break;
              case 'عن التطبيق':
                Navigator.pushNamed(context, AboutView.routeName);
                break;
              case 'تسجيل الخروج':
                _showLogoutDialog(context);
                break;
            }
          },
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("تأكيد"),
        content: const Text("هل تريد تسجيل الخروج؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // إغلاق الديالوج
              // ✅ استدعاء دالة الخروج من AuthController
              Provider.of<AuthController>(
                context,
                listen: false,
              ).logout(context);
            },
            child: const Text(
              "تسجيل الخروج",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const SettingItem({super.key, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground(context),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        constraints: const BoxConstraints(minHeight: 50),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SvgPicture.asset(Assets.imagesGo, width: isSmallScreen ? 16 : 20),
            Text(
              title,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.primaryText(context),
                fontSize: isSmallScreen ? 13 : 15,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w500,
              ),
            ),
            Image.asset(Assets.imagesSetting, width: isSmallScreen ? 20 : 24),
          ],
        ),
      ),
    );
  }
}
