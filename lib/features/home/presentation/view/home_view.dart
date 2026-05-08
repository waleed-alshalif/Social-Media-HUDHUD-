
import 'package:flutter/material.dart';
import 'package:hudhud/features/home/presentation/view/widget/home_drawer.dart';
import 'package:hudhud/features/home/presentation/view/widget/home_view_body.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
static const routeName='/home';

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    key: _scaffoldKey,
      drawer:const HomeDrawer(), 
      body: SafeArea(
        
        child: HomeViewBody(scaffoldKey: _scaffoldKey)),
    );
  }
}