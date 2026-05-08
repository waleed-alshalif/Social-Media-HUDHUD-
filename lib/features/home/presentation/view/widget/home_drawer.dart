import 'package:flutter/material.dart';
import 'package:hudhud/core/server_config.dart';
// import 'package:hudhud/core/Service/theme_service.dart';
import 'package:hudhud/core/theme/dark_light_toggle.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';
// import 'package:hudhud/features/auth/presentation/view/signin_view.dart';
import 'package:hudhud/features/profile/presentation/view/profile_view.dart';
// import 'package:hudhud/features/channel/new_channel_view.dart';
// import 'package:hudhud/features/contact/new_contact_view.dart';
import 'package:hudhud/features/group/new_group_view.dart';
import 'package:hudhud/features/setting/presentation/views/about_view.dart';
// import 'package:provider/provider.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // final themeService = Provider.of<ThemeService>(context);
    String fullJid = ServerConfig.currentUser;
    String username = fullJid.split('@')[0]; // أخذ الاسم فقط قبل @

    return SafeArea(
      child: Drawer(
        backgroundColor: AppColors.primaryBackground(context),
        child: Column(
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground(context),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(top: 16, left: 16, child: DarkLightToggle()),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.primaryButton,
                          child: const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          // 'مش وليد برضو',
                          username,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bold16(
                            context,
                          ).copyWith(fontSize: 18),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Text(
                        //   '7845464564',
                        //   style: AppTextStyles.regular12(
                        //     context,
                        //   ).copyWith(fontSize: 14),
                        //   maxLines: 1,
                        //   overflow: TextOverflow.ellipsis,
                        // ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
                  _buildListTile(
                    context,
                    icon: Icons.account_circle,
                    iconColor: AppColors.primaryButton,
                    title: "الملف الشخصي",
                    onTap: () {
                      Navigator.pushNamed(context, ProfileView.routeName);
                    },
                  ),
                  _buildListTile(
                    context,
                    icon: Icons.group_add,
                    iconColor: AppColors.getButtonColor(
                      context,
                      isPrimary: false,
                    ),
                    title: "مجموعة جديدة",
                    onTap: () {
                      Navigator.pushNamed(context, NewGroupView.routeName);
                    },
                  ),

                  // سيتم اضافة القنووات في المستقبل
                  // _buildListTile(
                  //   context,
                  //   icon: Icons.group_add,
                  //   iconColor: AppColors.getButtonColor(
                  //     context,
                  //     isPrimary: false,
                  //   ),
                  //   title: "قناة جديدة",
                  //   onTap: () {
                  //     Navigator.pushNamed(context, NewChannelView.routeName);
                  //   },
                  // ),

                  // سيتم اضافة الاتصال جهات الاتصال في المستقبل
                  // _buildListTile(
                  //   context,
                  //   icon: Icons.group_add,
                  //   iconColor: AppColors.getButtonColor(
                  //     context,
                  //     isPrimary: false,
                  //   ),
                  //   title: "اتصال جديد",
                  //   onTap: () {
                  //     Navigator.pushNamed(context, NewContactView.routeName);
                  //   },
                  // ),
                  _buildListTile(
                    context,
                    icon: Icons.info_outline,
                    iconColor: AppColors.getButtonColor(
                      context,
                      isPrimary: false,
                    ),
                    title: "حول هدهد ",
                    onTap: () {
                      Navigator.pushNamed(context, AboutView.routeName);
                    },
                  ),

                  // يوجد تسجيل خروج في الملف الشخصي
                  // _buildListTile(
                  //   context,
                  //   icon: Icons.logout,
                  //   iconColor: AppColors.primaryButton,
                  //   title: "تسجيل الخروج",
                  //   onTap: () {
                  //     Navigator.pushNamedAndRemoveUntil(
                  //       context,
                  //       SigninView.routeName,
                  //       (route) => false,
                  //     );
                  //   },
                  //   isLast: true,
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLast = false,
    Color? iconColor,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
            icon,
            color: iconColor ?? AppColors.secondaryText(context),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.primaryText(context),
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.secondaryText(context),
          ),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            indent: 24,
            endIndent: 24,
            color: AppColors.borderColor(context),
          ),
      ],
    );
  }
}
