import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class BottomNavigationBarEntity {
  final IconData solidIcon;
  final IconData regularIcon;

  BottomNavigationBarEntity({
    required this.solidIcon,
    required this.regularIcon,
  });
}

List<BottomNavigationBarEntity> get bottomNavigationBarItems => [
  BottomNavigationBarEntity(
    solidIcon: FontAwesomeIcons.solidMessage,
    regularIcon: FontAwesomeIcons.message,
  ),
  BottomNavigationBarEntity(
    solidIcon: FontAwesomeIcons.magnifyingGlass,
    regularIcon: FontAwesomeIcons.magnifyingGlass,
  ),
  BottomNavigationBarEntity(
    solidIcon: FontAwesomeIcons.robot,
    regularIcon: FontAwesomeIcons.robot,
  ),
  BottomNavigationBarEntity(
    solidIcon: FontAwesomeIcons.phone,
    regularIcon: FontAwesomeIcons.phone,
  ),
];
