// lib/features/group/new_group_view.dart
import 'package:flutter/material.dart';
import 'package:hudhud/features/group/widgets/new_group_view_body.dart';

class NewGroupView extends StatelessWidget {
  const NewGroupView({super.key});
static const routeName = '/new_group_view';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: NewGroupViewBody()),
    );
  }
}