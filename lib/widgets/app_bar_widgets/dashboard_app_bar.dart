import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../common_divider.dart';

class DashboardAppBar extends StatelessWidget {
  final String? title; // ✅ NEW
  final Widget? child;
  final bool isDrawer;
  final VoidCallback? onDrawerTap;

  const DashboardAppBar({
    super.key,
    this.title,
    this.child,
    this.isDrawer = false,
    this.onDrawerTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:  BoxDecoration(
        color: gWhiteColor,
        border: Border(
          bottom: BorderSide(
            color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
            width:2,
          ),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 1.5.w, top: 2.h, right: 3.w,bottom: 2.h),
            child: Row(
              children: [
                if (isDrawer)
                  InkWell(
                    onTap: onDrawerTap,
                    child: Icon(
                      Icons.menu_sharp,
                      color: gBlackColor,
                      size: 3.h,
                    ),
                  )
                else
                  SizedBox(
                    height: 7.h,
                    child: const Image(
                      image:
                      AssetImage("assets/images/logo1.png"),
                    ),
                  ),

                if (title != null) ...[
                  SizedBox(width: 1.w),
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
