import 'package:flutter/material.dart';

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final String countryCode; 
  final double width;
  final double height;
  final double fontSize;
  final String? Function(String?)? validator;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.countryCode = "+967",
    this.width = 357,
    this.height = 64,
    this.fontSize = 16,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
        shadows: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
         
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              countryCode,
              style: TextStyle(
                fontSize: fontSize,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ),
          const SizedBox(width: 10),

       
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.phone,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: const Color(0xFF1A1A1A),
                fontSize: fontSize,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: "أدخل رقم الهاتف",
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: const Color(0xFF616161),
                  fontSize: fontSize,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w400,
                ),
              ),
              validator: validator ??
                  (value) {
                    if (value == null || value.isEmpty) {
                      return "الرجاء إدخال رقم الهاتف";
                    } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                      return "الرجاء إدخال أرقام فقط";
                    }
                    return null;
                  },
            ),
          ),
        ],
      ),
    );
  }
}
