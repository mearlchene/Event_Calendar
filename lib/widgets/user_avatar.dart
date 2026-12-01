import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Round avatar. [avatar] is one of UserAvatar.options.
class UserAvatar extends StatelessWidget {
  final String avatar;
  final double radius;
  const UserAvatar({super.key, required this.avatar, this.radius = 20});

  static const options = ['avatar1', 'avatar2', 'avatar3'];

  static IconData iconFor(String a) {
    switch (a) {
      case 'avatar2':
        return Icons.face;
      case 'avatar3':
        return Icons.sentiment_satisfied_alt;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.green600,
      foregroundColor: AppColors.white,
      child: Icon(iconFor(avatar), size: radius * 1.1),
    );
  }
}
