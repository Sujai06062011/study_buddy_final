import 'package:flutter/material.dart';

// Color utility functions
Color hexToColor(String hexString) {
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

Color getColorWithOpacity(String hexColor, double opacity) {
  return hexToColor(hexColor).withOpacity(opacity);
}

// Design System Constants
class AppColors {
  static const Color primary = Color(0xFF3E68FF);
  static const Color secondary = Color(0xFFF2F6FF);
  static const Color accent = Color(0xFF00C2A8);
  static const Color textPrimary = Color(0xFF222222);
  static const Color textSecondary = Color(0xFF666666);
  static const Color border = Color(0xFFE0E0E0);
  static const Color background = Color(0xFFFFFFFF);
}

class AppSizes {
  static const double cornerRadius = 20.0;
  static const double buttonHeight = 54.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
}

// Career colors mapping for quick access
final Map<String, String> careerColors = {
  'mbbs': '#FF6B6B',
  'engineering': '#3E68FF',
  'ias': '#FF8C00',
  'iit': '#9C27B0',
  'lawyer': '#795548',
  'scientist': '#00C2A8',
  'food-scientist': '#4CAF50',
  'astronaut': '#2196F3',
};

// Career taglines for the grid
final Map<String, String> careerTaglines = {
  'mbbs': 'Medical',
  'engineering': 'Technology',
  'ias': 'Civil Services',
  'iit': 'Technology',
  'lawyer': 'Law',
  'scientist': 'Research',
  'food-scientist': 'Food Technology',
  'astronaut': 'Space Science',
};
