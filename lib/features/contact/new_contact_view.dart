import 'package:flutter/material.dart';
import 'package:hudhud/features/contact/widgets/new_contact_view_body.dart';

class NewContactView extends StatelessWidget {
  const NewContactView({super.key});
static const routeName = '/new_contact_view';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(child: NewContactViewBody()),);
    
  }
}