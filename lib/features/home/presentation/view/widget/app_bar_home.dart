import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hudhud/core/utils/app_colors.dart';
import 'package:hudhud/core/utils/app_images.dart';
import 'package:hudhud/features/home/presentation/view/widget/app_bar_home_detals.dart';
// import 'package:hudhud/features/home/presentation/view/widget/states_list_view.dart';

class AppBarHome extends StatelessWidget {
  final bool showStories;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const AppBarHome({
    super.key,
    required this.showStories,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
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
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const AppBarHomeDetals(),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          scaffoldKey.currentState?.openDrawer();
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          color: Colors.transparent,
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            Assets.imagesBarsSolid,
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // if (showStories) ...[
                  //   const SizedBox(height: 12),
                  //   // this is states list
                  //   // const StatesListView(),
                  // ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
