// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:hudhud/core/utils/app_colors.dart';
// import 'package:hudhud/core/utils/app_images.dart';
// import 'package:hudhud/core/widgets/input_search.dart';

// class AppBarSearch extends StatelessWidget {
//   const AppBarSearch({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       decoration: ShapeDecoration(
//         color: AppColors.secondaryBackground(context),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.only(
//             bottomLeft: Radius.circular(20),
//             bottomRight: Radius.circular(20),
//           ),
//         ),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: const InputSearch(),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/widgets/input_search.dart';

class AppBarSearch extends StatelessWidget {
  const AppBarSearch({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: AppColors.secondaryBackground(context),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.all(8.0),
        child: InputSearch(), 
      ),
    );
  }
}
