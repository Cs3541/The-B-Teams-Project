import 'package:flutter/material.dart';

enum SettingsModel {
  purple('Purple',
  Colors.deepPurple,  
  Colors.deepPurpleAccent,
  Colors.deepPurpleAccent,
  Colors.black54,
  Colors.white60,
  Color.fromARGB(255, 130, 85, 209),
  Colors.white60,
  Color(0xFF6E55A5),
  ),
  
  white('Pure White', 
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white),

  orange('Black and Orange',
    Colors.orange,
    Colors.black,
    Colors.orange,
    Colors.black,
    Colors.orange,
    Colors.black,
    Colors.orange,
    Colors.black,
  );

  final String label;
  
  final Color backgroundColor;
  final Color topBarBackground;
  final Color bottomBarBackground;
  final Color selectedIcon;
  final Color unselectedIcon;
  final Color boxBackground;
  final Color textColor;
  final Color buttonBackground;
  
  const SettingsModel(
    this.label, 
    this.backgroundColor,
    this.topBarBackground,
    this.bottomBarBackground,
    this.selectedIcon,
    this.unselectedIcon,
    this.boxBackground,
    this.textColor, 
    this.buttonBackground, 
    );
}
