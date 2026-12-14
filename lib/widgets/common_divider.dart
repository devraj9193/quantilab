import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/constants.dart';

class CommonDivider extends StatelessWidget {
  final double verticalMargin;
  final double horizontalMargin;
  final Color color;
  final double thickness;

  const CommonDivider({
    super.key,
    this.verticalMargin = 1,
    this.horizontalMargin = 0.0,
    this.color = borderColor,
    this.thickness = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: thickness,
      margin: EdgeInsets.symmetric(
        vertical: verticalMargin.h,
        horizontal: horizontalMargin.w,
      ),
      color: color,
    );
  }
}
