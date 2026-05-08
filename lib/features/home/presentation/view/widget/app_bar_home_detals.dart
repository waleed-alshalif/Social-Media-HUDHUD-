import 'package:flutter/material.dart';
// import 'package:hudhud/core/utils/app_images.dart';

// هذه صفحة تحويل تغيير اشارة الvpn 

class AppBarHomeDetals extends StatefulWidget {
  const AppBarHomeDetals({super.key});

  @override
  State<AppBarHomeDetals> createState() => _AppBarHomeDetalsState();
}

class _AppBarHomeDetalsState extends State<AppBarHomeDetals> {
  bool isVpnActive = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(28),
      ),
      // child: Stack(
      //   children: [
      //     AnimatedAlign(
      //       duration: const Duration(milliseconds: 300),
      //       curve: Curves.easeInOut,
      //       alignment: isVpnActive
      //           ? Alignment.centerRight
      //           : Alignment.centerLeft,
      //       child: AnimatedContainer(
      //         duration: const Duration(milliseconds: 300),
      //         width: 60,
      //         height: 34,
      //         decoration: BoxDecoration(
      //           color: Colors.white,
      //           borderRadius: BorderRadius.circular(28),
      //         ),
      //         child: Center(
      //           child: Image.asset(
      //             isVpnActive
      //                 ? Assets.imagesActiveVpns
      //                 : Assets.imagesInActiveVpns,
      //             width: 24,
      //             height: 24,
      //           ),
      //         ),
      //       ),
      //     ),
      //     Positioned.fill(
      //       child: GestureDetector(
      //         onTap: () {
      //           setState(() {
      //             isVpnActive = !isVpnActive;
      //           });
      //         },
      //         child: Container(color: Colors.transparent),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}
