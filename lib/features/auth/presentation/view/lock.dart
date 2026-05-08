import 'package:flutter/material.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/lock_view_body.dart';
// import 'package:hudhud/features/auth/presentation/view/widgets/signin_view_body.dart';

class LockView extends StatelessWidget {
  const LockView({super.key});
 static const routeName = 'lock';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: LockViewBody()),
    );
  }
}