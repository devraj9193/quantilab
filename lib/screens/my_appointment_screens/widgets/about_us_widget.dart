import 'package:quantilab_web/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

class AboutUsWidget extends StatelessWidget {
  final String title;
  final String answer;

  const AboutUsWidget({
    super.key,
    required this.title,
    required this.answer,
  });

  bool isValid(dynamic value) {
    return value != null &&
        value.toString().toLowerCase() != "null" &&
        value.toString() != "0";
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 0.5.h),
      child: RichText(
        textAlign: TextAlign.start,
        text: TextSpan(
          children: [
            TextSpan(
              text: "$title : ",
              style: TextStyle(
                fontFamily: fontBook,
                fontSize: fontSize12,
                color: gHintTextColor,
              ),
            ),
            TextSpan(
              text: answer,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize12,
                color: gBlackColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
