import 'package:flutter/material.dart';
import 'package:hudhud/features/home/presentation/view/home_view.dart';
// import 'package:hudhud/features/profile/presentation/view/Other_person_profile_view.dart';
// import 'package:hudhud/features/profile/presentation/view/profile_view.dart';
import 'package:hudhud/features/search/presentation/view/search_view.dart';

class MainViewBody extends StatelessWidget {
  const MainViewBody({super.key, required this.currentViewIndex});
  final int currentViewIndex;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentViewIndex,
      children: [HomeView(), SearchView(), SizedBox(), SizedBox(), SizedBox()],
    );
  }
}
