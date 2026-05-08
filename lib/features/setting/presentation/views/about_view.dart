import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/about_view_body.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

static const routeName = '/about_view';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: AboutViewBody()),
    );
  }
}