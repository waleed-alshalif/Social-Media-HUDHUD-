import 'package:flutter/material.dart';
import 'package:hudhud/features/home/presentation/view/widget/custom_bottom_navigation_bar.dart';
import 'package:hudhud/features/home/presentation/view/widget/main_view_body.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});
 static const routeName = '/main';

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
   int currentViewIndex = 0;
  void _onItemTapped(int index) {
    setState(() {
      currentViewIndex = index;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
       bottomNavigationBar: CustomBottomNavigationBar(
          currentIndex: currentViewIndex,
          onTap: _onItemTapped,
        ),
        body: MainViewBody(currentViewIndex: currentViewIndex),
    );
  }
}   