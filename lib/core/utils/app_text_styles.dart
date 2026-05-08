
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle bold20(BuildContext context) => TextStyle(
    fontSize: 20,
    color: AppColors.primaryText(context),
    fontWeight: FontWeight.w700,
  );

  static TextStyle bold22(BuildContext context) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    fontFamily: 'Cairo',
    color: AppColors.primaryText(context),
  );

  static TextStyle bold16(BuildContext context) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryText(context),
  );

  static TextStyle regular12(BuildContext context) => TextStyle(
    fontSize: 12,
    color: AppColors.secondaryText(context),
    fontFamily: 'Cairo',
    fontWeight: FontWeight.w400,
  );

  static TextStyle regular11(BuildContext context) => TextStyle(
    fontSize: 11,
    color: AppColors.secondaryText(context),
    fontFamily: 'Cairo',
    fontWeight: FontWeight.w400,
  );

  static TextStyle regular14(BuildContext context) => TextStyle(
    fontSize: 14,
    color: AppColors.primaryText(context),
    fontFamily: 'Cairo',
    fontWeight: FontWeight.w400,
  );

  static TextStyle regular15(BuildContext context) => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryText(context),
    fontFamily: 'Cairo',
  );

  static TextStyle bold30(BuildContext context) => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryText(context),
    fontFamily: 'Cairo',
  );

  static TextStyle medium14(BuildContext context) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryText(context),
    fontFamily: 'Cairo',
  );

  static TextStyle medium16(BuildContext context) => TextStyle(
    color: AppColors.primaryText(context),
    fontSize: 16.85,
    fontFamily: 'Caros',
    fontWeight: FontWeight.w500,
    height: 1,
  );

  static TextStyle semiBold18(BuildContext context) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    fontFamily: 'Cairo',
    color: AppColors.primaryText(context),
  );

  static TextStyle regular18(BuildContext context) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.italic,
    fontFamily: 'ABeeZee',
    color: AppColors.primaryText(context),
  );

  // Responsive text styles
  static TextStyle responsiveBold(BuildContext context, {double multiplier = 0.05}) => TextStyle(
    fontSize: MediaQuery.of(context).size.width * multiplier,
    color: AppColors.primaryText(context),
    fontWeight: FontWeight.w700,
  );

  static TextStyle responsiveRegular(BuildContext context, {double multiplier = 0.04}) => TextStyle(
    fontSize: MediaQuery.of(context).size.width * multiplier,
    color: AppColors.secondaryText(context),
    fontFamily: 'Cairo',
    fontWeight: FontWeight.w400,
  );
}