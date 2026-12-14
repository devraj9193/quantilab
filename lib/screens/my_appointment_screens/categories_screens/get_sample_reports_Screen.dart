import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../controllers/models/categories_model/get_sample_reports_model.dart';
import '../../../controllers/providers/categories_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_app_bar_widget.dart';
import '../../../widgets/common_widgets.dart';
import '../reports_pdf_view_screen.dart';

class GetSampleReportsScreen extends StatefulWidget {
  final Ongoing appointment;
  final bool isNotCompleted;

  const GetSampleReportsScreen({
    super.key,
    required this.appointment,
    this.isNotCompleted = false,
  });

  @override
  State<GetSampleReportsScreen> createState() => _GetSampleReportsScreenState();
}

class _GetSampleReportsScreenState extends State<GetSampleReportsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<CategoriesProvider>(context, listen: false)
          .fetchSampleReports(widget.appointment.id ?? 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return widget.isNotCompleted
        ? _mainView()
        : PopScope(
            canPop: false,
            child: Scaffold(
              backgroundColor: gWhiteColor,
              appBar: CommonAppBarWidget(
                showLogo: true,
                onBackTap: () => Navigator.pop(context),
              ),
              body: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: responsive.isMobile ? 0 : 28.w),
                child: _mainView(),
              ),
            ),
          );
  }

  Widget _mainView() {
    final provider = Provider.of<CategoriesProvider>(context);
    final items = provider.getSampleReportsList;

    if (provider.getSampleReportsLoading) {
      return Center(child: buildThreeBounceIndicator(color: primaryColor));
    }

    if (items.isEmpty) return Center(child: Text("No Reports"));

    final grouped = <String, List<SampleReports>>{};
    for (var r in items) {
      grouped.putIfAbsent(r.categoryName ?? "-", () => []).add(r);
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.isNotCompleted)
            Text('Reports Details', style: TextStyles().headingText()),
          SizedBox(height: 1.h),
          ...grouped.entries
              .map((entry) => _buildGroup(entry.key, entry.value)),
        ],
      ),
    );
  }

  Widget _buildGroup(String category, List<SampleReports> reports) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(category,
            style: TextStyle(
              fontSize: fontSize17,
              fontFamily: kFontMedium,
              color: primaryColor,
            )),
        SizedBox(height: 1.h),
        ...reports.map(_buildReportCard),
      ],
    );
  }

  Widget _buildReportCard(SampleReports report) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            offset: Offset(2, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow("Sample Description", report.name),
          _buildRow("Report Number", report.reportNo),
          _buildRow("Result", report.result),
          _buildRow("Comments", report.comments),
          _buildRow("Actual", report.actualScore),
          _buildRow("Target", report.targetScore),
          if (report.report != null && report.report != "null")
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ReportsPdfViewScreen(pdfUrl: report.report!),
                  ),
                ),
                icon: Icon(Icons.picture_as_pdf, color: primaryColor),
                label: Text("View",
                    style: TextStyle(
                      fontSize: fontSize13,
                      fontFamily: kFontMedium,
                      color: primaryColor,
                    )),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 3,
              child: Text("$title : ",
                  style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: kFontMedium,
                      color: gBlackColor))),
          Expanded(
              flex: 5,
              child: value == "null"
                  ? Text("   -")
                  : Text(value ?? "-",
                      style: TextStyle(
                          fontSize: fontSize14,
                          fontFamily: kFontBook,
                          color: gBlackColor))),
        ],
      ),
    );
  }
}
