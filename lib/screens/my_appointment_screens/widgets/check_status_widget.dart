import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../utils/constants.dart';

class CheckStatusWidget extends StatelessWidget {
  final String isCompleted;
  final bool isSub;

  const CheckStatusWidget({
    super.key,
    required this.isCompleted,
    this.isSub = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = isSub
        ? getSubCategoryStatusIcon(isCompleted)
        : getCategoryStatusIcon(isCompleted);

    final bgColor = isSub
        ? getSubCategoryBackgroundColor(isCompleted)
        : getCategoryBackgroundColor(isCompleted);

    if (iconData == null || bgColor == null) return const SizedBox(); // No display

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Icon(
        iconData.icon,
        color: iconData.color,
        size: 1.8.h,
      ),
    );
  }
}

class StatusIconData {
  final IconData icon;
  final Color color;

  StatusIconData(this.icon, this.color);
}

// ✅ CATEGORY icon logic
StatusIconData? getCategoryStatusIcon(String status) {
  switch (status) {
    case '2':
      return StatusIconData(Icons.check_circle, Colors.green);
    case '1':
      return StatusIconData(Icons.timelapse, Colors.orange);
    case '0':
      return null;
    default:
      return StatusIconData(Icons.help_outline, primaryColor);
  }
}

// ✅ CATEGORY background color
Color? getCategoryBackgroundColor(String status) {
  switch (status) {
    case '2':
      return Colors.green.withOpacity(0.2);
    case '1':
      return Colors.orange.withOpacity(0.2);
    case '0':
      return null;
    default:
      return primaryColor.withOpacity(0.2);
  }
}

// ✅ SUBCATEGORY icon logic
StatusIconData? getSubCategoryStatusIcon(String status) {
  switch (status) {
    case '1':
      return StatusIconData(Icons.check_circle, Colors.green);
    case '0':
      return null;
    default:
      return StatusIconData(Icons.help_outline, primaryColor);
  }
}

// ✅ SUBCATEGORY background color
Color? getSubCategoryBackgroundColor(String status) {
  switch (status) {
    case '1':
      return Colors.green.withOpacity(0.2);
    case '0':
      return null;
    default:
      return primaryColor.withOpacity(0.2);
  }
}
