import 'dart:ui';
import 'package:flutter/material.dart';
class OnboardingEntity {
  final int index;
   final Color Function(BuildContext) backgroundColor;
  final String text;

  const OnboardingEntity({
    required this.index,
    required this.backgroundColor,
    required this.text,
  });
}