import 'package:flutter/material.dart';
import 'package:hudhud/features/profile/presentation/view/widgets/profile_view_body.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});
static const routeName = '/profile';
  @override
  Widget build(BuildContext context) {
     return Scaffold(body: SafeArea(child: ProfileViewBody()));
  }
}