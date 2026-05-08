import 'package:flutter/material.dart';

import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/core/widgets/custom_button.dart';
import 'package:hudhud/core/widgets/custom_input_field.dart';
import 'package:hudhud/features/contact/widgets/header_text.dart';
import 'package:hudhud/features/contact/widgets/phone_input_field.dart';

class NewContactViewBody extends StatefulWidget {
  const NewContactViewBody({super.key});

  @override
  State<NewContactViewBody> createState() => _NewContactViewBodyState();
}

class _NewContactViewBodyState extends State<NewContactViewBody> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم إنشاء جهة الاتصال بنجاح ✅")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundShapes(),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const HeaderText(text: 'انشاء جهة اتصال '),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 100),

                      CustomInputField(
                        hint: ' الاسم الاول',
                        width: screenWidth * 0.85,
                        keyboardType: TextInputType.text,
                        controller: _firstNameController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "الرجاء إدخال الاسم الأول";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      CustomInputField(
                        hint: ' اللقب ',
                        width: screenWidth * 0.85,
                        keyboardType: TextInputType.text,
                        controller: _lastNameController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "الرجاء إدخال اللقب";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      PhoneInputField(
                        controller: _phoneController,
                        countryCode: "+967",
                      ),
                      const SizedBox(height: 40),

                      CustomButton(text: 'انشاء اتصال', onPressed: _submit),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
