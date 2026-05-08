import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/delet_messageg_view_body.dart';

class DeletMessageView extends StatelessWidget {
  const DeletMessageView({super.key});

 static const routeName = 'delet_message';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: DeletMessagegViewBody()),
    );
  }
}