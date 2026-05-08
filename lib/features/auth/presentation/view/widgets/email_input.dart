import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/widgets/custom_input_field.dart';

class EmailOrUsernameInput extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final TextEditingController? controller;
  final String hintText;
  final String? Function(String?)? validator;

  const EmailOrUsernameInput({
    super.key,
    this.onChanged,
    this.initialValue,
    this.controller,
    this.validator,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,

      child: Container(
        padding: const EdgeInsets.all(8),
        child: CustomInputField(
          hint: hintText,
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: validator ?? _defaultValidator,
        ),
      ),
    );
  }

  String? _defaultValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني أو اسم المستخدم';
    }
    return null;
  }
}

class PasswordInput extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final TextEditingController? controller;
  final String? hintText;
  final String? Function(String?)? validator;

  const PasswordInput({
    super.key,
    this.onChanged,
    this.initialValue,
    this.controller,
    this.hintText,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: CustomInputField(
          hint: hintText ?? 'كلمة المرور',
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
      ),
    );
  }
}
