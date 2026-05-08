// lib/feature/group/widgets/add_member.dart
import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/domain/entities/user.dart'; // تأكد من المسار

class AddMember extends StatelessWidget {
  final UserEntity user;
  final bool isSelected;
  final VoidCallback onTap;

  const AddMember({
    super.key,
    required this.user,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // ✅ مربع الاختيار (Checkbox) في اليسار
            Checkbox(
              value: isSelected,
              activeColor: AppColors.primaryButton,
              onChanged: (val) => onTap(),
            ),

            // Replace the Expanded Text widget in add_member.dart:
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user.name.isNotEmpty ? user.name : user.username,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : const Color(0xFF061F35),
                      fontSize: 15,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // [NEW] Show @username below the display name
                  if (user.name.isNotEmpty && user.name != user.username)
                    Text(
                      '@${user.username}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // الصورة (إذا كان للمستخدم صورة نعرضها، وإلا الصورة الافتراضية)
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: user.avatar.isNotEmpty
                    ? Image.network(
                        user.avatar,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) =>
                            Image.asset(Assets.imagesChatLoProfile),
                      )
                    : Image.asset(
                        Assets.imagesChatLoProfile,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
