import 'package:flutter/material.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/signin_view_body.dart';

class SigninView extends StatelessWidget {
  const SigninView({super.key});
static const routeName = '/signin';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: SigninViewBody()),
    );
  }
}