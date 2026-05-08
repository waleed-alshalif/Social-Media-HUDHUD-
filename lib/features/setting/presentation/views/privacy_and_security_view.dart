import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/privacy_and_security_view_body.dart';

class PrivacyAndSecurityView extends StatelessWidget {
  const PrivacyAndSecurityView({super.key});

static const routeName = '/privacy_and_security';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: PrivacyAndSecurityViewBody()),
    );
  }
}