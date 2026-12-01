import 'package:flutter/material.dart';

enum SettingsModel {
  purple('Purple',
  // Background color
  Colors.deepPurple,
  // Top bar background color  
  Colors.deepPurpleAccent,
  // Bottom bar background color
  Colors.deepPurpleAccent,
  // Selected icon color
  Colors.black54,
  // Unselected icon color
  Colors.white60,
  // Box background color
  Color.fromARGB(255, 130, 85, 209),
  // Text color
  Colors.white60,
  // Button background color
  Color(0xFF6E55A5),
  ),

  orange('Orange',
  // Background color
  Color.fromARGB(255, 224, 74, 29),
  // Top bar background color
  Colors.deepOrange,
  // Bottom bar background color
  Colors.deepOrange,
  // Selected icon color
  Color.fromARGB(255, 255, 145, 0),
  // Unselected icon color
  Colors.black,
  // Box background color
  Color.fromARGB(255, 245, 127, 23),
  // Text color
  Colors.black,
  // Button background color
  Color.fromARGB(255, 255, 145, 0),
  ),

  ocean('Ocean',
  // Background color
  Color.fromARGB(255, 0, 105, 148),
  // Top bar background color
  Color.fromARGB(255, 214, 192, 112),
  // Bottom bar background color
  Color.fromARGB(255, 214, 192, 112),
  // Selected icon color
  Color.fromARGB(255, 0, 73, 102),
  // Unselected icon color
  Colors.white,
  // Box background color
  Color.fromARGB(255, 0, 124, 173),
  // Text color
  Colors.white,
  // Button background color
  Color.fromARGB(255, 0, 85, 119),
  ),

  white('Pure White', 
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white,
  Colors.white);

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
