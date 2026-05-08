import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/account_view_body.dart';

class AccountView extends StatelessWidget {
  const AccountView({super.key});

static const routeName = '/acount_view';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: AccountViewBody()),
    );
  }
}