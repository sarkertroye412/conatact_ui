import 'package:flutter/material.dart';

/// Palette matching the reference UI's colored avatar circles
/// (purple, blue, green, orange, pink, teal, violet).
const List<Color> _avatarColors = [
  Color(0xFF6C63FF),
  Color(0xFF2F80ED),
  Color(0xFF27AE60),
  Color(0xFFF2994A),
  Color(0xFFEB5288),
  Color(0xFF17A2A2),
  Color(0xFF9B51E0),
];

/// Deterministically picks a color for a contact based on their name,
/// so the same contact always gets the same avatar color.
Color avatarColorForName(String name) {
  final trimmed = name.trim().toLowerCase();
  if (trimmed.isEmpty) return _avatarColors.first;
  final sum = trimmed.codeUnits.fold<int>(0, (a, b) => a + b);
  return _avatarColors[sum % _avatarColors.length];
}
