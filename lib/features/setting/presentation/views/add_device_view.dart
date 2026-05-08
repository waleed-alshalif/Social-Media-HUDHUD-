import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/add_device_view_body.dart';

class AddDeviceView extends StatelessWidget {
  const AddDeviceView({super.key});
static const routeName = 'add_device';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: AddDeviceViewBody()),
    );
  }
}