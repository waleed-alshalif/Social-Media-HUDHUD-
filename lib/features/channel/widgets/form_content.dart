import 'package:flutter/material.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_input_field.dart';

class FormContent extends StatelessWidget {
  const FormContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 35.09,
      top: 347,
      child: SizedBox(
        width: 357,
        height: 282,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  CustomInputField(hint: 'اسم القناة', width: 267),
                  SizedBox(height: 32),
                  CustomInputField(hint: '  ... وصف القناة'),
                ],
              ),
            ),
            Positioned(
              left: 0,
              top: 204,
              child: CustomButton(
                text: 'انشاء قناة',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
