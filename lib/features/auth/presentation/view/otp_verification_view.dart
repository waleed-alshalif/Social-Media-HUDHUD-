// lib/features/auth/presentation/view/otp_verification_view.dart
import 'package:flutter/material.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/otp_verification_view_body.dart';

class OtpVerificationView extends StatelessWidget {
  static const routeName = '/otp';
  final String email; 

  const OtpVerificationView({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: OtpVerificationViewBody(email: email),
      ),
    );
  }
}
