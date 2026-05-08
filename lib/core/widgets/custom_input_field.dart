// import 'package:flutter/material.dart';

// class CustomInputField extends StatelessWidget {
//   final String hint;
//   final double width;
//   final double height;
//   final double fontSize;
//   final TextAlign textAlign;
//   final TextInputType keyboardType;
//   final TextEditingController? controller;
//   final String? Function(String?)? validator;

//   const CustomInputField({
//     Key? key,
//     required this.hint,
//     this.width = 357,
//     this.height = 64,
//     this.fontSize = 16,
//     this.textAlign = TextAlign.right,
//     this.keyboardType = TextInputType.text,
//     this.controller,
//     this.validator,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: width,
//       height: height,
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       decoration: ShapeDecoration(
//         color: Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         shadows: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 5,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Center(
//         child: TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           textAlign: textAlign,
//           style: TextStyle(
//             color: const Color(0xFF1A1A1A),
//             fontSize: fontSize,
//             fontFamily: 'Cairo',
//             fontWeight: FontWeight.w500,
//           ),
//           decoration: InputDecoration(
//             hintText: hint,
//             border: InputBorder.none,
//             hintStyle: TextStyle(
//               color: const Color(0xFF616161),
//               fontSize: fontSize,
//               fontFamily: 'Cairo',
//               fontWeight: FontWeight.w400,
//             ),
//           ),
//           validator: validator,
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';

class CustomInputField extends StatelessWidget {
  final String hint;
  final double width;
  final double height;
  final double fontSize;
  final TextAlign textAlign;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  // final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final bool showBorder;

  const CustomInputField({
    Key? key,
    required this.hint,
    this.width = 357,
    this.height = 64,
    this.fontSize = 16,
    this.textAlign = TextAlign.right,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.controller,
    this.validator,
    this.onChanged,
    this.initialValue,
    // this.borderColor = ,
    this.borderWidth = 1.0,
    this.borderRadius = 10.0,
    this.showBorder = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: ShapeDecoration(
        color: AppColors.textField(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: showBorder
              ? BorderSide(
                  color: AppColors.border(context),
                  width: borderWidth,
                )
              : BorderSide.none,
        ),
        shadows: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: TextFormField(
          controller: controller,
          initialValue: initialValue,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textAlign: textAlign,
          style: TextStyle(
            color: AppColors.chatTextReceiver(context),
            fontSize: fontSize,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: const Color(0xFF616161),
              fontSize: fontSize,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w400,
            ),
            contentPadding: EdgeInsets.zero,
          ),
          validator: validator,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
