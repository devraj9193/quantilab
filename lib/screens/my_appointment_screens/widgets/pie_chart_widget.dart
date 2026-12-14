import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controllers/models/categories_model/get_answers_model.dart';
import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../utils/constants.dart';

class PieChartWidget extends StatelessWidget {
  final Ongoing appointment;
  final List<Answers> answers;
  final String title;

  const PieChartWidget({
    super.key,
    required this.answers,
    required this.title, required this.appointment,
  });

  static const List<String> labels = [
    "Complying",
    "Need Improvement",
    "NC",
    "NA"
  ];

  String getUILabel(String value) {
    if (appointment.client?.complyingTypeId == "2") {
      switch (value) {
        case "Complying":
          return "Complying";
        case "Need Improvement":
          return "Minor NC";
        case "NC":
          return "Major NC";
        case "NA":
          return "NA";
        default:
          return value;
      }
    }
    return value;
  }

  static final List<Color> colors = [
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.grey,
  ];

  @override
  Widget build(BuildContext context) {
    final counts = _generateCounts();
    final total = counts.values.fold(0, (a, b) => a + b);

    if (total == 0) {
      return Center(child: Text("No data selected yet."));
    }

    return Padding(
      padding: EdgeInsets.only(top: 3.h,bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: 12.h,
              width: 12.h,
              child: PieChart(
                PieChartData(
                  sections: _buildSections(counts),
                  centerSpaceRadius: 0,
                  sectionsSpace: 2,
                ),
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(child:
          _buildLegend(counts, total),),
        ],
      ),
    );
  }

  Map<String, int> _generateCounts() {
    return {
      for (var label in labels)
        label: answers.where((a) => a.response?.answer == label).length
    };
  }

  List<PieChartSectionData> _buildSections(Map<String, int> counts) {
    return List.generate(labels.length, (i) {
      final value = counts[labels[i]]!;
      return PieChartSectionData(
        value: value.toDouble(),
        title: value == 0 ? '' : value.toString(),
        color: colors[i],
        radius: 60,
        titleStyle: TextStyle(
          color: Colors.white,
          fontSize: fontSize12,
          fontFamily: fontMedium,
        ),
      );
    });
  }

  Widget _buildLegend(Map<String, int> counts, int total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(labels.length, (i) {
        final label = labels[i];
        final count = counts[label]!;
        final percent = total == 0 ? 0 : (count / total * 100).round();
        return Padding(
          padding: EdgeInsets.only(bottom: 1.h),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: Text(
                  "${getUILabel(label)} ($percent%)",
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontMedium,
                    color: gBlackColor,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// class PieChartWidget extends StatelessWidget {
//   final List<Answers> answers;
//   final String title;
//
//   const PieChartWidget({super.key, required this.answers, required this.title,});
//
//   @override
//   Widget build(BuildContext context) {
//
//     return GestureDetector(
//       child: Icon(Icons.pie_chart, color: primaryColor),
//       onTap: () {
//
//         showDialog(
//           context: context,
//           builder: (_) => AlertDialog(
//             title: Center(
//               child: Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: fontSize16,
//                   fontFamily: fontMedium,
//                   color: primaryColor,
//                 ),
//               ),
//             ),
//             content: buildDialog(),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("Close"),
//               ),
//             ],
//           ),
//         );
//         // _showGraphPopup(context);
//       },
//     );
//
//   }
//
//   buildDialog(){
//     final counts = {
//       "Complying": 0,
//       "Need Improvement": 0,
//       "NC": 0,
//       "NA": 0,
//     };
//     for (var ans in answers) {
//       final option = ans.response?.answer;
//       if (option != null && counts.containsKey(option)) {
//         counts[option] = counts[option]! + 1;
//       }
//     }
//
//     final total = counts.values.fold(0, (a, b) => a + b);
//     if (total == 0) {
//       return Center(child: Text("No data selected yet."));
//     }
//
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         SizedBox(
//           height: 20.h,
//           child: PieChart(
//             PieChartData(
//               sections: _buildSections(counts),
//               centerSpaceRadius: 0,
//               sectionsSpace: 2,
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         _buildLegend(),
//       ],
//     );
//   }
//
//   List<PieChartSectionData> _buildSections(Map<String, int> counts) {
//     final List<Color> colors = [
//       Colors.green,
//       Colors.orange,
//       Colors.red,
//       Colors.grey.shade700,
//     ];
//     final List<String> labels = ["Complying", "Need Improvement", "NC", "NA"];
//
//     return List.generate(labels.length, (index) {
//       final label = labels[index];
//       final value = counts[label]!;
//       return PieChartSectionData(
//         value: value.toDouble(),
//         title: value == 0 ? '' : value.toString(),
//         color: colors[index],
//         radius: 80,
//         titleStyle: TextStyle(
//           color: Colors.white,
//           fontSize: fontSize12,
//           fontFamily: fontMedium,
//         ),
//       );
//     });
//   }
//
//   Widget _buildLegend() {
//     final List<Color> colors = [
//       Colors.green,
//       Colors.orange,
//       Colors.red,
//       Colors.grey.shade700,
//     ];
//     final List<String> labels = ["Complying", "Need Improvement", "NC", "NA"];
//
//     return Padding(
//       padding: EdgeInsets.only(top: 2.h),
//       child: Wrap(
//         alignment: WrapAlignment.center,
//         spacing: 6.w,
//         runSpacing: 1.5.h,
//         children: List.generate(labels.length, (index) {
//           return Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 14,
//                 height: 14,
//                 decoration: BoxDecoration(
//                   color: colors[index],
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               SizedBox(width: 1.w),
//               Text(
//                 labels[index],
//                 style: TextStyle(
//                   fontSize: fontSize13,
//                   fontFamily: fontMedium,
//                   color: gBlackColor,
//                 ),
//               ),
//             ],
//           );
//         }),
//       ),
//     );
//   }
// }
