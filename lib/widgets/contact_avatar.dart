import 'package:flutter/material.dart';
import '../utils/avatar_colors.dart';

class ContactAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final double fontSize;

  const ContactAvatar({
    super.key,
    required this.name,
    this.radius = 26,
    this.fontSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: avatarColorForName(name),
      child: Text(
        _initials(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: fontSize,
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
