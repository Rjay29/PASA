import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'Textbooks':
      return Icons.menu_book_rounded;
    case 'Uniforms':
      return Icons.checkroom_rounded;
    case 'Lab gowns':
      return Icons.science_rounded;
    case 'Calculators':
      return Icons.calculate_rounded;
    default:
      return Icons.architecture_rounded;
  }
}

const _tints = [Color(0xFFFFD9A0), Color(0xFFBFE3DC), Color(0xFFF8C8C0), Color(0xFFD5D0F2), Color(0xFFCFE6B8)];

Color categoryTint(String category) {
  final i = categories.indexOf(category);
  return _tints[i < 0 ? 0 : i];
}