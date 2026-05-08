import 'package:flutter/material.dart';
import 'package:hudhud/features/auth/presentation/view/lock.dart';
import 'package:hudhud/features/auth/presentation/view/tow_step_verfifcation.dart';
import 'package:hudhud/features/setting/presentation/views/add_device_view.dart';
import 'package:hudhud/features/setting/presentation/views/block_view.dart';
import 'package:hudhud/features/setting/presentation/views/delet_message_view.dart';
import 'package:hudhud/features/setting/presentation/views/deteils_account_view.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/PrivacySecuritySetting.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/app_bar_setting.dart';

class PrivacyAndSecurityViewBody extends StatelessWidget {
  const PrivacyAndSecurityViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppBarSetting(title: 'الخصوصية والأمان '),
        Container(
          decoration: ShapeDecoration(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SizedBox(height: 20),
              PrivacySecuritySetting(
                title: 'الأمان',
                options: [
                  'التحقق بخطوتين',
                  'حذف الرسائل تلقائيا',
                  'اغلاق بكلمة مرور',
                  'المستخدمين المحظورين',
                  'الاجهزة',
                ],
                routes: [
                  TowStepVerfifcation.routeName,
                  DeletMessageView.routeName,
                  LockView.routeName,
                  BlockView.routeName,
                  AddDeviceView.routeName,
                ],
              ),
              const SizedBox(height: 20),
              PrivacySecuritySetting(
                title: 'الخصوصية',
                extraTexts: ['الكل', 'الكل', 'جهات اتصالي', 'لا أحد', 'الكل'],
                options: ['الحساب'],
                routes: [DeteilsAccountView.routeName, '', '', '', ''],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
