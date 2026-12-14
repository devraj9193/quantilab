import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/categories_model/get_appointments_model.dart';
import '../../controllers/providers/categories_provider.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'widgets/categories_bar_chart.dart';
import 'widgets/categories_common_widget.dart';
import 'widgets/points_display.dart';

class PointsScreen extends StatefulWidget {
  final Ongoing apt;

  const PointsScreen({super.key, required this.apt});

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<CategoriesProvider>().fetchCategories(
            context,
            widget.apt.checklistId ?? 0,
            widget.apt.id ?? 0,
          );
    });
  }

  double _toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoriesProvider>();
    final categories = provider.filteredCategories;

    final weightage = _toDouble(widget.apt.weightageScore);
    final sample = _toDouble(widget.apt.sampleScore);
    final overall = _toDouble(widget.apt.overallScore);

    final width = MediaQuery.of(context).size.width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1100;

    final crossAxisCount = isMobile ? 1 : (isTablet ? 2 : 3);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: SafeArea(
          child: Column(
            children: [
              CommonAppBar(
                title: widget.apt.client?.name ?? '',
                subtitle: 'Points',
                onBack: () {
                  NavigationHelper.pop(context);
                },
                trailing: IconButton(
                  tooltip: 'View Category Chart',
                  onPressed: () {
                    NavigationHelper.push(
                      context,
                      CategoriesBarChart(
                        appointment: widget.apt,
                        categories: context
                            .read<CategoriesProvider>()
                            .filteredCategories,
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.bar_chart_rounded,
                    color: gBlackColor,
                    size: 3.h,
                  ),
                ),
              ),
              Expanded(
                child: provider.isLoading
                    ? Center(
                        child: buildThreeBounceIndicator(color: primaryColor),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 4.w : 3.w,
                              vertical: 2.h,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1500,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Score overview
                                    if (weightage > 0 ||
                                        sample > 0 ||
                                        overall > 0)
                                      _buildScoreOverview(
                                        weightage: weightage,
                                        sample: sample,
                                        overall: overall,
                                        isMobile: isMobile,
                                      ),

                                    SizedBox(height: 2.h),

                                    // Category heading
                                    _buildSectionHeading(
                                      title: 'Category Performance',
                                      subtitle:
                                          'View earned points and completion percentage',
                                      count: categories.length,
                                    ),

                                    SizedBox(height: 1.8.h),

                                    if (categories.isEmpty)
                                      _buildEmptyState()
                                    else
                                      GridView.builder(
                                        itemCount: categories.length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: crossAxisCount,
                                          mainAxisSpacing: 14,
                                          crossAxisSpacing: 14,
                                          mainAxisExtent: isMobile ? 105 : 125,
                                        ),
                                        itemBuilder: (context, index) {
                                          final category = categories[index];

                                          final percentage = _toDouble(
                                            category.totalPercentage,
                                          ).clamp(0.0, 100.0);

                                          return _buildCategoryCard(
                                            category: category,
                                            percentage: percentage,
                                            isMobile: isMobile,
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreOverview({
    required double weightage,
    required double sample,
    required double overall,
    required bool isMobile,
  }) {
    final total = weightage + sample;
    final remaining = (100 - total).clamp(0.0, 100.0);

    final pieValues = [
      weightage.clamp(0.0, 100.0),
      sample.clamp(0.0, 100.0),
      if (remaining > 0) remaining,
    ];

    final pieColors = [
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.grey.shade300,
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 3.w : 22),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Score Overview',
            style: TextStyle(
              fontSize: fontSize14,
              fontFamily: kFontMedium,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 1.5.h),
          if (isMobile)
            Column(
              children: [
                _buildPieChart(pieValues, pieColors),
                SizedBox(height: 2.h),
                _buildScoreDetails(
                  weightage,
                  sample,
                  remaining,
                  overall,
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: _buildPieChart(pieValues, pieColors),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  flex: 6,
                  child: _buildScoreDetails(
                    weightage,
                    sample,
                    remaining,
                    overall,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPieChart(List<double> values, List<Color> colors) {
    final total = values.fold<double>(0, (sum, value) => sum + value);

    final sections = List.generate(values.length, (index) {
      final value = values[index];
      final percent = total > 0 ? (value / total) * 100 : 0.0;

      return PieChartSectionData(
        color: colors[index],
        value: value,
        title: '${percent.toStringAsFixed(0)}%',
        titleStyle: TextStyle(
          fontSize: 11.dp,
          fontFamily: kFontMedium,
          color: gWhiteColor,
        ),
        radius: 55,
        borderSide: BorderSide(
          color: gWhiteColor,
          width: 2,
        ),
      );
    });

    return SizedBox(
      height: 180,
      child: Center(
        child: PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 35,
            sectionsSpace: 3,
            startDegreeOffset: -90,
          ),
        ),
      ),
    );
  }

  Widget _buildScoreDetails(
    double weightage,
    double sample,
    double remaining,
    double overall,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildScoreRow(
          'Weightage Score',
          weightage,
          Colors.green.shade600,
        ),
        SizedBox(height: 1.3.h),
        _buildScoreRow(
          'Sample Score',
          sample,
          Colors.orange.shade600,
        ),
        SizedBox(height: 1.3.h),
        _buildScoreRow(
          'Remaining',
          remaining,
          Colors.grey.shade400,
        ),
        SizedBox(height: 1.5.h),
        Divider(color: Colors.grey.shade200),
        SizedBox(height: 1.h),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Score',
                style: TextStyle(
                  fontSize: fontSize14,
                  fontFamily: kFontMedium,
                  color: gBlackColor,
                ),
              ),
              Text(
                '${overall.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 19,
                  fontFamily: kFontMedium,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScoreRow(
    String title,
    double value,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: fontSize13,
              fontFamily: kFontBook,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          '${value.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: fontSize13,
            fontFamily: kFontMedium,
            color: gBlackColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeading({
    required String title,
    required String subtitle,
    required int count,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: fontSize16,
                  fontFamily: kFontMedium,
                  color: gBlackColor,
                ),
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: kFontBook,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count Categories',
            style: TextStyle(
              fontSize: fontSize12,
              fontFamily: kFontMedium,
              color: primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard({
    required dynamic category,
    required double percentage,
    required bool isMobile,
  }) {
    final color = getColorFromPercentage(percentage);

    final imageSize = isMobile ? 30.0 : 40.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: EdgeInsets.all(isMobile ? 10 : 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryColor.withValues(alpha: 0.18),
                    primaryColor.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SizedBox(
                width: imageSize,
                height: imageSize,
                child: ThumbnailView(
                  context: context,
                  imageUrl: category.file ?? '',
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.contain,
                  borderRadius: 10,
                  enablePreview: false,
                  lazyLoad: false,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize13,
                    fontFamily: kFontMedium,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: kFontMedium,
                  color: color,
                ),
              ),
              SizedBox(height: 5),
              PointsDisplay(
                earnedPoints: category.totalEarnedPoints,
                possiblePoints: category.totalPossiblePoints,
                totalPercentage: category.totalPercentage,
                backgroundColor: color,
                isCompleted: category.isCompleted,
                isOpacity: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 5.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 45,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 1.h),
          Text(
            'No categories available',
            style: TextStyle(
              fontSize: fontSize14,
              fontFamily: kFontMedium,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Category performance will appear here.',
            style: TextStyle(
              fontSize: fontSize12,
              fontFamily: kFontBook,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
