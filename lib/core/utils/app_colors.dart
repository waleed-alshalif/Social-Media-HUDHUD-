import 'package:flutter/material.dart';

class AppColors {
  static Color primaryBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      // ? const Color(0xff1A1A1A)
      ? const Color(0xff212121)
      : const Color(0xffF5F5F0);

  static Color secondaryBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xffC19A6B)
      : const Color(0xffE6D8C3);

  static Color primaryText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xffF5F5F0)
      // : const Color(0xff1A1A1A);
      : const Color(0xff212121);

  static Color secondaryText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xffC19A6B)
      : const Color(0xffC19A6B);

  static Color borderColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xff7B5E3B)
      : const Color(0xffD1BFA3);

  static Color secondaryButton(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Color(0xffB87333)
      : Color(0xff8C6239);

  static Color chatButtonsender(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      // ? Color(0xffD4AF37)
      ? Color(0xFF9E7444)
      // : Color(0xffE6D8C3);  //
      : Color(0xFFE6D8C3);

  static Color chatButtonresive(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      // ? Color(0xff9E7B4F)
      ? Color(0xff2E2E2E)
      // : Color(0xffFFFFFF);
      : Color(0xffFFFFFF);

  static Color inputMessage(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      // ? const Color(0xff6C6A6A)
      ? const Color(0xff3C3A3A)
      // : const Color(0xffFFFFFF);
      : const Color(0xffFFFFFF);

  static Color backgroundShapes(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xff8C6239)
      : const Color(0x80E6D8C3);

  static Color iconColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.white
      : const Color(0xFF8C6239);

  static Color chatTextSender(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors
            .white // نص أسود على الفقاعة الذهبية في الوضع الليلي
      // : const Color(0xff1A1A1A); // نص غامق على الفقاعة الفاتحة في النهاري
      : const Color(0xff212121); // نص غامق على الفقاعة الفاتحة في النهاري

  static Color chatTextReceiver(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors
            .white // نص أبيض على الفقاعة البنية في الوضع الليلي
      // : const Color(0xff1A1A1A); // نص غامق على الفقاعة البيضاء في النهاري
      : const Color(0xff212121); // نص غامق على الفقاعة البيضاء في النهاري

  static Color active(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      // ? Color(0xff1A1A1A)
      ? Color(0xff212121)
      : Color(0xff7B5E3B);

  static Color textField(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      // ? const Color(0xff1A1A1A)
      ? const Color(0xff212121)
      : const Color(0xffF5F5F0);

  static Color border(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color.fromARGB(141, 245, 245, 240)
      : const Color.fromARGB(125, 26, 26, 26);

  // static const Color primaryButton = Color(0xffD4AF37);
  static const Color primaryButton = Color(0xffF2CC0F);
  static const Color primaryButtonTransparent = Color(0x80E6D8C3);

  static Color getButtonColor(BuildContext context, {bool isPrimary = true}) {
    return isPrimary ? primaryButton : secondaryButton(context);
  }

  // تدرج لوني فخم للهوية البصرية (ذهبي مشرق إلى نحاسي)
  static const LinearGradient primaryButtonGradient = LinearGradient(
    colors: [
      Color(0xffF2CC0F), // اللون الحالي الساطع
      Color(0xffC19A6B), // اللون الثانوي الموجود في الهوية
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
