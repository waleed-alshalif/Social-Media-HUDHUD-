import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/deteils_account_view_body.dart';

class DeteilsAccountView extends StatelessWidget {
  const DeteilsAccountView({super.key});
static const routeName = 'deteils_account';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: DeteilsAccountViewBody()),
    );
  }
}