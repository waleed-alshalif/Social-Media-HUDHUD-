import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/core/utils/app_text_styles.dart';

class CustomCopyText extends StatelessWidget {
  final VoidCallback? onExit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;
  final VoidCallback? onForward;

  const CustomCopyText({
    super.key,
    this.onExit,
    this.onCopy,
    this.onDelete,
    this.onReply,
    this.onForward,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Row(
          children: [
            GestureDetector(
              onTap: onDelete,
              child: SvgPicture.asset(Assets.imagesDeletesvg,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 3),
            GestureDetector(
              onTap: onReply,
              child: SvgPicture.asset(Assets.imagesReply,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 3),
            GestureDetector(
              onTap: onCopy,
              child: SvgPicture.asset(Assets.imagesCopy,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onExit,
              child: SvgPicture.asset(Assets.imagesChatBack,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class CustomDownlodFile extends StatelessWidget {
  final VoidCallback? onExit;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;
  final VoidCallback? onDownload;
  final VoidCallback? onEdit;

  const CustomDownlodFile({
    super.key,
    this.onExit,
    this.onDelete,
    this.onReply,
    this.onDownload,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Row(
          children: [
            GestureDetector(
              onTap: onDelete,
              child: SvgPicture.asset(Assets.imagesDeletesvg,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 3),
            GestureDetector(
              onTap: onReply,
              child: SvgPicture.asset(Assets.imagesReply,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 3),
            GestureDetector(
              onTap: onDownload,
              child: SvgPicture.asset(Assets.imagesDownlodFile,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 3),
            GestureDetector(
              onTap: onEdit,
              child: SvgPicture.asset(Assets.imagesEditText,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onExit,
              child: SvgPicture.asset(Assets.imagesChatBack,
                colorFilter: ColorFilter.mode(AppColors.iconColor(context), BlendMode.srcIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class CustomReplyAndForward extends StatelessWidget {
  final VoidCallback? onReply;
  final VoidCallback? onForward;

  const CustomReplyAndForward({
    super.key,
    this.onReply,
    this.onForward,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Row(
          children: [
            GestureDetector(
              onTap: onReply,
              child: Row(
                children: [
                  SvgPicture.asset(
                    Assets.imagesReply,
                    colorFilter: ColorFilter.mode(
                      AppColors.iconColor(context),
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'Reply',
                    style: AppTextStyles.regular12(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.iconColor(context),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            GestureDetector(
              onTap: onForward,
              child: Row(
                children: [
                  Text(
                    'Forward',
                    style: AppTextStyles.regular12(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.iconColor(context),
                    ),
                  ),
                  const SizedBox(width: 3),
                  SvgPicture.asset(
                    Assets.imagesForward,
                    colorFilter: ColorFilter.mode(
                      AppColors.iconColor(context),
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
