import 'package:quantilab_web/utils/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../utils/constants.dart';
import '../../../widgets/common_app_bar_widget.dart';

///appointments widgets
String formatDate(String inputDate) {
  DateTime date = DateTime.parse(inputDate);
  return DateFormat("MMM dd").format(date);
  // return "${_monthName(date.month)} ${date.day}";
}

String formattedDate(String inputDate) {
  DateTime date = DateTime.parse(inputDate);
  return DateFormat('EEE MMM d, y').format(date);
}

Widget appointmentIcon(String type) {
  switch (type.toLowerCase()) {
    case 'manually':
      return Icon(Icons.edit_note, color: gBlackColor, size: 2.h); // Manual
    case 'scheduled':
      return Icon(Icons.schedule, color: gBlackColor, size: 2.h); // Scheduled
    default:
      return Icon(Icons.help_outline); // Unknown type
  }
}

Future<void> launchPhoneCall(String phoneNumber) async {
  final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    throw 'Could not launch $uri';
  }
}

Future<void> launchEmail(BuildContext context, String email) async {
  final Uri emailUri = Uri(
    scheme: 'mailto',
    path: email,
    // queryParameters: {
    //   'subject': 'Hello from Flutter',
    //   'body': 'This is a sample email.'
    // },
  );

  if (await canLaunchUrl(emailUri)) {
    await launchUrl(emailUri);
  } else {
    AppConfig().showSnackBar(context, "No email app available.", isError: true);
  }
}

Future<void> launchMap(BuildContext context, String address) async {
  final Uri url = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
  );

  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } else {
    AppConfig().showSnackBar(
      context,
      "Could not open map for: $address",
      isError: true,
    );
  }
}

// date_utils.dart
bool isTodayTargetDate(String date) {
  // Parse the fixed target date
  final targetDate = DateTime.parse(date);

  // Get today's date without time
  final today = DateTime.now();
  final todayDateOnly = DateTime(today.year, today.month, today.day);

  // Compare the two dates
  return todayDateOnly == targetDate;
}

Widget headerWidget(
    {required BuildContext context, required Widget child, Widget? bottomBar}) {
  return PopScope(
    canPop: false,
    child: Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: gWhiteColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () => Navigator.pop(context),
      ),
      body: child,
      bottomNavigationBar: bottomBar,
    ),
  );
}

String getAnswers(String option) {
  switch (option) {
    case "Complying":
      return "Complying";
    case "Need Improvement":
      return "Need Improvement";
    case "NC":
      return "NC";
    case "NA":
      return "NA";
    default:
      return "";
  }
}

Color getOptionColor(String option) {
  switch (option) {
    case "Complying":
      return Colors.green;
    case "Need Improvement":
      return Colors.yellow[700]!;
    case "NC":
      return Colors.red;
    case "NA":
      return Colors.grey;
    default:
      return Colors.white;
  }
}

IconData getIconForOption(String option) {
  switch (option) {
    case "Complying":
      return Icons.check_circle_outline;
    case "Need Improvement":
      return Icons.warning_amber_rounded;
    case "NC":
      return Icons.cancel_outlined;
    default:
      return Icons.help_outline;
  }
}

double getPointsForOption(String option, double tpp) {
  switch (option) {
    case "Complying":
      return tpp;
    case "Need Improvement":
      return tpp * 0.5;
    default:
      return 0;
  }
}

String getStatus(String option) {
  switch (option) {
    case "Complying":
      return "1";
    case "Need Improvement":
      return "2";
    case "NC":
      return "3";
    case "NA":
      return "0";
    default:
      return "";
  }
}

///role_id == 1 show auditor name in appointments///
Widget buildRoleBasedText({
  required int? roleId,
  required String? text,
}) {
  if (roleId != 1 || !_isValid(text)) return const SizedBox();
  return Text(
    text!,
    style: TextStyle(
      color: gBlackColor,
      fontSize: fontSize13,
      fontFamily: kFontBook,
    ),
  );
}

bool _isValid(String? value) {
  return value != null &&
      value.trim().isNotEmpty &&
      value.trim().toLowerCase() != 'null';
}

Color getColorFromPercentage(double percentage) {
  if (percentage > 80) {
    return Colors.green;
  } else if (percentage >= 60) {
    return Colors.orange;
  } else {
    return secondaryColor;
  }
}
