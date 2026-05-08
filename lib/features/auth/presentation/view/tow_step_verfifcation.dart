import 'package:flutter/material.dart';
import 'package:hudhud/features/auth/presentation/view/widgets/tow_step_verfifcation_body.dart';

class TowStepVerfifcation extends StatelessWidget {
  const TowStepVerfifcation({super.key});
static const  String routeName = 'tow_step_verfifcation';
  @override
  Widget build(BuildContext context) {
  
     return Scaffold(
     body: SafeArea(child: TowStepVerfifcationBody()),
    );
  }
}