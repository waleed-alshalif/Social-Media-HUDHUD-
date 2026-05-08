import 'package:flutter/material.dart';
import 'package:hudhud/features/on_boarding/presentation/view/widgets/onboardaing_view_body.dart';

class OnBoardingView extends StatelessWidget {
  const OnBoardingView({super.key});
static const routeName = '/onboarding';
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: OnBoardingViewBody()));
  }
}
