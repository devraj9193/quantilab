import 'package:quantilab_web/utils/opacity_to_alpha.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

class PointsDisplay extends StatelessWidget {
  final dynamic earnedPoints;
  final dynamic possiblePoints;
  final dynamic totalPercentage;
  final dynamic isCompleted;
  final Color backgroundColor;
  final Color textColor;
  final bool isSub;
  final bool isOpacity;

  const PointsDisplay({
    super.key,
    required this.earnedPoints,
    required this.possiblePoints,
    this.totalPercentage,
    required this.isCompleted,
    this.backgroundColor = primaryColor,
    this.textColor = gWhiteColor,
    this.isSub = false,
    this.isOpacity = false,
  });

  bool shouldShowZeroPoints() {
    final String completed = isCompleted?.toString() ?? '';
    return (isSub && completed == '1') || (!isSub && completed == '2');
  }

  bool isValid(dynamic value) {
    if (value == null || value.toString().toLowerCase() == "null") return false;
    if (value.toString() == "0" && !shouldShowZeroPoints()) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final String earnedStr = earnedPoints?.toString() ?? "0";
    final String possibleStr = possiblePoints?.toString() ?? "0";

    final double earned = double.tryParse(earnedStr) ?? 0;
    final double possible = double.tryParse(possibleStr) ?? 0;

    // Check overall validity for showing
    final bool shouldShow = isValid(earnedStr) && isValid(possibleStr);
    if (!shouldShow) return const SizedBox.shrink();

    // Avoid division by zero
    final double percentage = possible > 0 ? (earned / possible) * 100 : 0;
    final String formattedPercentage = percentage.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor.withAlpha(AlphaHelper.fromOpacity(isOpacity ? 1 : 0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text: "$earnedStr/$possibleStr ",
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize11,
                color: textColor,
              ),
            ),
            TextSpan(
              text: isSub ? "" : "($totalPercentage%)",
              // text: isSub ? "($formattedPercentage)" : "($totalPercentage%)",
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize10,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}




// import 'package:QuantiLAB/utils/constants.dart';
// import 'package:flutter/material.dart';
//
// class PointsDisplay extends StatelessWidget {
//   final dynamic earnedPoints;
//   final dynamic possiblePoints;
//   final dynamic isCompleted;
//   final Color backgroundColor;
//   final bool isSub;
//
//   const PointsDisplay({
//     super.key,
//     required this.earnedPoints,
//     required this.possiblePoints,
//     required this.isCompleted,
//     this.backgroundColor = primaryColor,
//     this.isSub = false,
//   });
//
//   bool isValid(dynamic value) {
//     return value != null &&
//         value.toString().toLowerCase() != "null" &&
//         value.toString() != "0";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (!isValid(earnedPoints) || !isValid(possiblePoints)) {
//       return const SizedBox.shrink();
//     }
//
//     final double earned = double.tryParse(earnedPoints.toString()) ?? 0;
//     final double possible = double.tryParse(possiblePoints.toString()) ?? 1;
//
//     final double percentage = (earned / possible) * 100;
//     final String formattedPercentage = percentage.toStringAsFixed(1); // e.g. 69.2
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: backgroundColor.withOpacity(0.5),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: RichText(textAlign: TextAlign.center,
//         text: TextSpan(
//           children: [
//             // TextSpan(
//             //   text: "Points: ",
//             //   style: TextStyle(
//             //     fontFamily: fontBook,
//             //     fontSize: fontSize10,
//             //     color: gWhiteColor,
//             //   ),
//             // ),
//             TextSpan(
//               text: "$earnedPoints/$possiblePoints ",
//               style: TextStyle(
//                 fontFamily: fontMedium,
//                 fontSize: fontSize11,
//                 color: gWhiteColor,
//               ),
//             ),
//             TextSpan(
//               text: "($formattedPercentage%)",
//               style: TextStyle(
//                 fontFamily: fontMedium,
//                 fontSize: fontSize10,
//                 color: gWhiteColor,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
