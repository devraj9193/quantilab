
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import 'package:quantilab_web/utils/constants.dart';

import '../../../controllers/models/categories_model/categories_model.dart';
import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';

class CategoriesBarChart extends StatelessWidget {
  final Ongoing appointment;
  final List<Categories> categories;

  const CategoriesBarChart({
    super.key,
    required this.categories,
    required this.appointment,
  });

  double _getPercentage(Categories category) {
    final value =
        double.tryParse(category.totalPercentage ?? '0') ?? 0;
    return value.clamp(0.0, 100.0);
  }

  Color _getBarColor(double percentage) {
    if (percentage >= 80) {
      return const Color(0xFF16A085);
    } else if (percentage >= 50) {
      return const Color(0xFF3498DB);
    } else if (percentage >= 30) {
      return const Color(0xFFF39C12);
    }
    return const Color(0xFFE76F51);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isTablet = MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1024;

    return Scaffold(
      backgroundColor: gBgColor,
      body: SafeArea(
        child: categories.isEmpty
            ? const Center(
          child: Text(
            'No category data available',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
        )
            : LayoutBuilder(
          builder: (context, constraints) {
            final chartHeight = isMobile
                ? 300.0
                : isTablet
                ? 350.0
                : 420.0;

            final barWidth = isMobile
                ? 25.0
                : isTablet
                ? 32.0
                : 42.0;

            final chartWidth = categories.length *
                (isMobile ? 75.0 : isTablet ? 95.0 : 115.0);

            return Column(
              children: [
                CommonAppBar(
                  title: appointment.client?.name ?? '',
                  subtitle: 'Category Chart',
                  onBack: () {
                    NavigationHelper.pop(context);
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 4.w : 2.w,
                      vertical: 2.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary card
                        _buildSummaryCard(),

                        SizedBox(height: 2.h),

                        // Chart card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 3.w : 2.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Category Performance',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF263238),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Percentage completion by category',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 25),

                              SizedBox(
                                height: chartHeight,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: chartWidth
                                        .clamp(
                                      constraints.maxWidth - 20,
                                      double.infinity,
                                    ),
                                    child: BarChart(
                                      BarChartData(
                                        alignment:
                                        BarChartAlignment.spaceAround,
                                        maxY: 110,
                                        minY: 0,
                                        barGroups: List.generate(
                                          categories.length,
                                              (index) {
                                            final percentage =
                                            _getPercentage(
                                              categories[index],
                                            );

                                            final color =
                                            _getBarColor(percentage);

                                            return BarChartGroupData(
                                              x: index,
                                              barRods: [
                                                BarChartRodData(
                                                  toY: percentage,
                                                  width: barWidth,
                                                  borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft:
                                                    Radius.circular(8),
                                                    topRight:
                                                    Radius.circular(8),
                                                  ),
                                                  gradient: LinearGradient(
                                                    begin:
                                                    Alignment.bottomCenter,
                                                    end: Alignment.topCenter,
                                                    colors: [
                                                      color.withValues(alpha: 0.65),
                                                      color,
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                        gridData: FlGridData(
                                          show: true,
                                          drawVerticalLine: false,
                                          horizontalInterval: 20,
                                          getDrawingHorizontalLine: (value) {
                                            return FlLine(
                                              color: Colors.grey.shade200,
                                              strokeWidth: 1,
                                              dashArray: [5, 5],
                                            );
                                          },
                                        ),
                                        borderData: FlBorderData(
                                          show: false,
                                        ),
                                        titlesData: FlTitlesData(
                                          topTitles: const AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: false,
                                            ),
                                          ),
                                          rightTitles: const AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: false,
                                            ),
                                          ),
                                          leftTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 42,
                                              interval: 20,
                                              getTitlesWidget: (value, meta) {
                                                return Text(
                                                  '${value.toInt()}%',
                                                  style: TextStyle(
                                                    fontSize:
                                                    isMobile ? 10 : 12,
                                                    color:
                                                    Colors.grey.shade600,
                                                    fontWeight:
                                                    FontWeight.w500,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 65,
                                              getTitlesWidget: (value, meta) {
                                                final index = value.toInt();

                                                if (index < 0 ||
                                                    index >=
                                                        categories.length) {
                                                  return const SizedBox();
                                                }

                                                return Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                    top: 10,
                                                  ),
                                                  child: SizedBox(
                                                    width: isMobile ? 65 : 90,
                                                    child: Text(
                                                      categories[index].name ??
                                                          '',
                                                      textAlign:
                                                      TextAlign.center,
                                                      maxLines: 2,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize:
                                                        isMobile ? 9 : 11,
                                                        fontWeight:
                                                        FontWeight.w600,
                                                        color: Colors
                                                            .grey.shade700,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        barTouchData: BarTouchData(
                                          enabled: true,
                                          touchTooltipData:
                                          BarTouchTooltipData(
                                            getTooltipColor: (_) =>
                                            const Color(0xFF263238),
                                            // tooltipRoundedRadius: 8,
                                            getTooltipItem:
                                                (group, groupIndex, rod,
                                                rodIndex) {
                                              final category =
                                              categories[group.x];

                                              return BarTooltipItem(
                                                '${category.name ?? ''}\n${rod.toY.toStringAsFixed(1)}%',
                                                const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 15),

                              _buildLegend(),
                            ],
                          ),
                        ),

                        SizedBox(height: 2.h),

                        // Category details
                        _buildCategoryDetails(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final total = categories.length;

    final average = categories.isEmpty
        ? 0.0
        : categories
        .map((e) => _getPercentage(e))
        .reduce((a, b) => a + b) /
        total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF287B72),
            Color(0xFF165C56),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryItem(
              'Categories',
              total.toString(),
              Icons.category_outlined,
            ),
          ),
          Container(
            height: 45,
            width: 1,
            color: Colors.white24,
          ),
          Expanded(
            child: _summaryItem(
              'Average Score',
              '${average.toStringAsFixed(1)}%',
              Icons.analytics_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 23),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      children: [
        _legendItem('Excellent', const Color(0xFF16A085)),
        _legendItem('Good', const Color(0xFF3498DB)),
        _legendItem('Average', const Color(0xFFF39C12)),
        _legendItem('Low', const Color(0xFFE76F51)),
      ],
    );
  }

  Widget _legendItem(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(categories.length, (index) {
            final category = categories[index];
            final percentage = _getPercentage(category);
            final color = _getBarColor(percentage);

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.name ?? '',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 7,
                      backgroundColor: Colors.grey.shade100,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
