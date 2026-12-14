import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../../controllers/providers/categories_provider.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import 'answer_view_page.dart';

class AnswerScreen extends StatefulWidget {
  final Ongoing appointment;

  const AnswerScreen({super.key, required this.appointment});

  @override
  State<AnswerScreen> createState() => _AnswerScreenState();
}

class _AnswerScreenState extends State<AnswerScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  late AnimationController _pageAnimationController;
  late AnimationController _tabAnimationController;

  final List<String> apiTabs = [
    'Need Improvement',
    "NC",
    // 'Non Complying',
    'Complying',
    'NA'
  ];

  List<String> get uiTabs {
    if (widget.appointment.client?.complyingTypeId == "2") {
      return ['Minor NC', 'Major NC', 'Complying', 'NA'];
    }

    return apiTabs;
  }

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: apiTabs.length, vsync: this);

    _pageAnimationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    _tabAnimationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));

    _hitApi(0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _pageAnimationController.forward();
        _tabAnimationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageAnimationController.dispose();
    _tabAnimationController.dispose();
    super.dispose();
  }

  void _hitApi(int index) {
    final apiValue = apiTabs[index];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = Provider.of<CategoriesProvider>(context, listen: false);

      provider.fetchCompletedAnswers(
          context, apiValue, widget.appointment.id ?? 0);
    });

    _tabAnimationController
      ..reset()
      ..forward();
  }

  Widget _buildAnimatedSection(
      {required Widget child,
      double beginY = 0.08,
      double start = 0,
      double end = 1}) {
    final animation = CurvedAnimation(
      parent: _pageAnimationController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: Offset(0, beginY), end: Offset.zero)
            .animate(animation),
        child: child,
      ),
    );
  }

  Widget _buildAnimatedTabView({required Widget child}) {
    return AnimatedBuilder(
      animation: _tabAnimationController,
      child: child,
      builder: (context, child) {
        final value =
            Curves.easeOutCubic.transform(_tabAnimationController.value);

        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: Transform.scale(scale: 0.98 + (0.02 * value), child: child),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final isMobile = responsive.isMobile;

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: SafeArea(
          child: Column(
            children: [
              // =========================================================
              // COMMON APP BAR
              // =========================================================
              CommonAppBar(
                title: widget.appointment.client?.name ?? 'Answers',
                subtitle: 'Completed Answers',
                onBack: () {
                  Navigator.pop(context);
                },
              ),

              // =========================================================
              // CONTENT
              // =========================================================
              Expanded(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: isMobile ? 3.w : 5.w),
                  child: Column(
                    children: [
                      SizedBox(height: isMobile ? 1.5.h : 2.h),

                      // ===================================================
                      // TAB BAR
                      // ===================================================
                      _buildAnimatedSection(
                        start: 0,
                        end: 0.65,
                        child: _buildTabBar(isMobile: isMobile),
                      ),

                      SizedBox(height: isMobile ? 1.5.h : 2.h),

                      // ===================================================
                      // TAB VIEW
                      // ===================================================
                      Expanded(
                        child: _buildAnimatedSection(
                          start: 0.2,
                          end: 1,
                          child: TabBarView(
                            controller: _tabController,
                            physics: const BouncingScrollPhysics(),
                            children: apiTabs.map((tabName) {
                              return _buildAnimatedTabView(
                                child: AnswerTabView(
                                    appointmentId: widget.appointment.id ?? 0,
                                    tabName: tabName),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================================
  // MODERN TAB BAR
  // =====================================================================

  Widget _buildTabBar({required bool isMobile}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 5 : 6),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.04)),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        labelPadding: EdgeInsets.symmetric(horizontal: isMobile ? 4 : 6),
        onTap: (index) {
          _hitApi(index);
          setState(() {});
        },
        tabs: uiTabs.asMap().entries.map((entry) {
          final index = entry.key;
          final title = entry.value;

          return AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              final selected = _tabController.index == index;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 13 : 18,
                    vertical: isMobile ? 10 : 11),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            primaryColor.withValues(alpha: 0.18),
                            primaryColor.withValues(alpha: 0.08),
                          ],
                        )
                      : null,
                  color: selected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? primaryColor.withValues(alpha: 0.18)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: selected ? 7 : 5,
                      height: selected ? 7 : 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? primaryColor
                            : gHintTextColor.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: selected ? kFontMedium : kFontBook,
                        fontSize: selected
                            ? (isMobile ? 11.dp : 12.dp)
                            : (isMobile ? 10.dp : 11.dp),
                        color: selected ? primaryColor : gBlackColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:provider/provider.dart';
//
// import '../../../../controllers/models/categories_model/get_appointments_model.dart';
// import '../../../../controllers/providers/categories_provider.dart';
// import '../../../../utils/constants.dart';
// import '../../../../utils/opacity_to_alpha.dart';
// import '../../../../utils/responsive_helper.dart';
// import '../../../../widgets/common_app_bar_widget.dart';
// import 'answer_view_page.dart';
//
// class AnswerScreen extends StatefulWidget {
//   final Ongoing appointment;
//
//   const AnswerScreen({super.key, required this.appointment});
//
//   @override
//   State<AnswerScreen> createState() => _AnswerScreenState();
// }
//
// class _AnswerScreenState extends State<AnswerScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//
//   final List<String> apiTabs = [
//     'Need Improvement',
//     'Non Complying',
//     'Complying',
//     'NA',
//   ];
//
//   List<String> get uiTabs {
//     if (widget.appointment.client?.complyingTypeId == "2") {
//       return [
//         'Minor NC',     // Need Improvement
//         'Major NC',     // Non Complying
//         'Complying',
//         'NA',
//       ];
//     }
//     return apiTabs;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: apiTabs.length, vsync: this);
//
//     // Initial API call
//     _hitApi(0);
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   void _hitApi(int index) {
//     final apiValue = apiTabs[index];
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = Provider.of<CategoriesProvider>(context, listen: false);
//       provider.fetchCompletedAnswers(
//           context, apiValue, widget.appointment.id ?? 0);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     return Scaffold(
//       backgroundColor: gWhiteColor,
//       appBar: CommonAppBarWidget(
//         showLogo: false,
//         elevation: 1,
//         showTitleText: true,
//         title: widget.appointment.client?.name,
//         onBackTap: () => Navigator.pop(context),
//       ),
//       body: Padding(
//         padding: EdgeInsets.symmetric(horizontal: responsive.isMobile ? 3.w : 15.w),
//         child: Column(
//           children: [
//             SizedBox(height: 1.5.h),
//             TabBar(
//               controller: _tabController,
//               isScrollable: true,
//               indicatorColor: Colors.transparent,tabAlignment:TabAlignment.start,
//               dividerColor: Colors.transparent,
//               labelPadding: EdgeInsets.symmetric(horizontal: responsive.isMobile ? 4 :0),
//               labelColor: primaryColor,
//               unselectedLabelColor: gBlackColor,
//               onTap: (index) {
//                 _hitApi(index);
//               },
//               tabs: uiTabs.asMap().entries.map((entry) {
//                 final index = entry.key;
//                 final tab = entry.value;
//                 return Tab(
//                   child: AnimatedBuilder(
//                     animation: _tabController,
//                     builder: (context, _) {
//                       final bool isSelected =
//                           _tabController.index == index;
//
//                       return Container(
//                         padding:
//                         EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
//                         decoration: BoxDecoration(
//                           color: isSelected
//                               ? primaryColor.withAlpha(
//                             AlphaHelper.fromOpacity(0.2),
//                           )
//                               : Colors.transparent,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           tab,
//                           style: TextStyle(
//                             fontFamily:
//                             isSelected ? fontMedium : fontBook,
//                             fontSize: isSelected ? fontSize14 : fontSize12,
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               }).toList(),
//             ),
//             Expanded(
//               child: TabBarView(
//                 controller: _tabController,
//                 children: apiTabs.map((tabName) {
//                   return AnswerTabView(
//                     appointmentId: widget.appointment.id!,
//                     tabName: tabName, // API VALUE ONLY
//                   );
//                 }).toList(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
