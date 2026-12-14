import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/models/categories_model/categories_model.dart';
import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../controllers/providers/categories_provider.dart';
import '../../../utils/constants.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../widgets/categories_common_widget.dart';
import '../../../widgets/common_widgets.dart';
import '../widgets/points_display.dart';
import 'categories_screen.dart';
import 'faq_screen.dart';

class SubCategoriesScreen extends StatefulWidget {
  final Categories category;
  final Ongoing appointment;
  final UserDetails? userDetails;
  final bool isUpcoming;
  final int tapIndex;
  const SubCategoriesScreen({
    super.key,
    required this.category,
    required this.appointment,
    this.isUpcoming = false,
    required this.tapIndex,
    this.userDetails,
  });

  @override
  State<SubCategoriesScreen> createState() => _SubCategoriesScreenState();
}

class _SubCategoriesScreenState extends State<SubCategoriesScreen>
    with TickerProviderStateMixin {
  TabController? tabController;

  @override
  void initState() {
    super.initState();
    debugPrint("sub cat : ${widget.category.checklistId}");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<CategoriesProvider>();
      provider.fetchSubCategories(
        context,
        widget.category.id ?? 0,
        widget.appointment.id ?? 0,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final subCate = context.watch<CategoriesProvider>().subCategories;

    if (subCate.isNotEmpty &&
        (tabController == null || tabController!.length != subCate.length)) {
      tabController?.dispose();
      tabController = TabController(length: subCate.length, vsync: this);
    }
  }

  @override
  void dispose() {
    tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoriesProvider>();
    final subCate = provider.subCategories;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: provider.isSubCatLoading
            ? Center(child: buildThreeBounceIndicator(color: primaryColor))
            : subCate.isEmpty
                ? Center(child: Text("No questions found."))
                : tabController == null
                    ? SizedBox.shrink()
                    : Column(
                        children: [
                          CommonAppBar(
                            title: widget.appointment.client?.name ?? '',
                            subtitle: widget.category.name ?? '',
                            onBack: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CategoriesScreen(
                                    appointment: widget.appointment,
                                    isUpcoming: widget.isUpcoming,
                                    tapIndex: widget.tapIndex,
                                    userDetails: widget.userDetails,
                                  ),
                                ),
                              );
                            },
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PointsDisplay(
                                  earnedPoints:
                                      widget.category.totalEarnedPoints,
                                  possiblePoints:
                                      widget.category.totalPossiblePoints,
                                  totalPercentage:
                                      widget.category.totalPercentage,
                                  backgroundColor: getColorFromPercentage(
                                    double.parse(widget.category.totalPercentage
                                        .toString()),
                                  ),
                                  isCompleted: widget.category.isCompleted,
                                  isOpacity: true,
                                ),
                              ],
                            ),
                          ),
                          // Tabs
                          Container(
                            color: gWhiteColor,
                            height: 70,
                            margin: EdgeInsets.symmetric(
                                vertical: 2.h, horizontal: 2.w),
                            child: TabBar(
                              controller: tabController,
                              isScrollable: true,
                              dividerColor: Colors.transparent,
                              tabAlignment: TabAlignment.start,
                              indicator: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              labelStyle: TextStyle(
                                fontFamily: fontMedium,
                                fontSize: fontSize13,
                                color: gWhiteColor,
                              ),
                              unselectedLabelStyle: TextStyle(
                                fontFamily: fontBook,
                                fontSize: fontSize12,
                                color: gHintTextColor,
                              ),
                              labelPadding:
                                  EdgeInsets.symmetric(horizontal: 2.w),
                              indicatorPadding:
                                  EdgeInsets.symmetric(horizontal: -2.w),
                              tabs: subCate.map((subCat) {
                                return SizedBox(
                                  height: 70,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        subCat.name ?? '',
                                        style: TextStyle(
                                          fontSize: fontSize13,
                                          fontFamily: kFontMedium,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 4),
                                      PointsDisplay(
                                        earnedPoints: subCat.totalEarnedPoints,
                                        possiblePoints:
                                            subCat.totalPossiblePoints,
                                        isCompleted: subCat.isCompleted,
                                        isSub: true,
                                        textColor: primaryColor,
                                        backgroundColor: gWhiteColor,
                                        isOpacity: true,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          // Tab content
                          Expanded(
                            child: TabBarView(
                              controller: tabController,
                              children: subCate.map((subCat) {
                                return FaqScreen(
                                  key: ValueKey(
                                    '${widget.appointment.id}_'
                                        '${widget.category.id}_'
                                        '${subCat.id}',
                                  ),
                                  subCategories: subCat,
                                  categories: widget.category,
                                  appointment: widget.appointment,
                                  isUpcoming: widget.isUpcoming,
                                  tapIndex: widget.tapIndex,
                                  userDetails: widget.userDetails,
                                );
                              //   FaqScreen(
                              //     subCategories: subCat,
                              //     categories: widget.category,
                              //     appointment: widget.appointment,
                              //     tapIndex: widget.tapIndex,
                              //     userDetails: widget.userDetails,
                              //   );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
      ),
    );
  }
}

// class _SubCategoriesScreenState extends State<SubCategoriesScreen> {
//   @override
//   void initState() {
//     super.initState();
//     debugPrint("sub cat : ${widget.category.checklistId}");
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = Provider.of<CategoriesProvider>(context, listen: false);
//       provider.fetchSubCategories(
//           widget.category.id ?? 0, widget.appointment.id ?? 0);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     final provider = context.watch<CategoriesProvider>();
//     final subCate = provider.subCategories;
//
//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         appBar: CommonAppBarWidget(
//           showLogo: false,
//           showTitleText: true,
//           title: widget.category.name ?? '',
//           customAction:Padding(
//             padding: EdgeInsets.only(right: 2.w),
//             child: PointsDisplay(
//               earnedPoints: widget.category.totalEarnedPoints,
//               possiblePoints: widget.category.totalPossiblePoints,
//               totalPercentage: widget.category.totalPercentage,
//               backgroundColor: getColorFromPercentage(double.parse(
//                   widget.category.totalPercentage.toString())),
//               isCompleted: widget.category.isCompleted,
//               isOpacity: true,
//             ),
//           ),
//           onBackTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => CategoriesScreen(
//                   appointment: widget.appointment,
//                   isUpcoming: widget.isUpcoming,
//                   tapIndex: widget.tapIndex,
//                   userDetails: widget.userDetails,
//                 ),
//               ),
//             );
//           },
//         ),
//         body: provider.isSubCatLoading
//             ? Center(
//                 child: buildThreeBounceIndicator(color: primaryColor),
//               )
//             : subCate.isEmpty
//                 ? Center(child: Text("No questions found."))
//                 : Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       SizedBox(height: 2.h),
//                       Expanded(
//                         child: RefreshIndicator(
//                           onRefresh: () async {
//                             await Provider.of<CategoriesProvider>(context,
//                                     listen: false)
//                                 .fetchSubCategories(
//                               widget.category.id ?? 0,
//                               widget.appointment.id ?? 0,
//                             );
//                           },
//                           child: responsive.isMobile
//                               ? ListView.builder(
//                                   physics:
//                                       const AlwaysScrollableScrollPhysics(),
//                                   itemCount: subCate.length,
//                                   itemBuilder: (context, index) {
//                                     final subCat = subCate[index];
//                                     return _buildSubCategoryCard(
//                                         subCat, responsive);
//                                   },
//                                 )
//                               : GridView.builder(
//                                   physics:
//                                       const AlwaysScrollableScrollPhysics(),
//                                   gridDelegate:
//                                       SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount:
//                                         3, // ✅ 2 columns on larger screens
//                                     childAspectRatio:
//                                         2.6, // Adjust so it looks like list view
//                                   ),
//                                   itemCount: subCate.length,
//                                   itemBuilder: (context, index) {
//                                     final subCat = subCate[index];
//                                     return _buildSubCategoryCard(
//                                         subCat, responsive);
//                                   },
//                                 ),
//                         ),
//                       ),
//                     ],
//                   ),
//       ),
//     );
//   }
//
//   Widget _buildSubCategoryCard(
//       SubCategories subCat, ResponsiveHelper responsive) {
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: 0.h,
//         left: responsive.isMobile ? 5.w : 1.w,
//         right: responsive.isMobile ? 5.w : 1.w,
//         top: responsive.isMobile ? 2.h : 4.h,
//       ),
//       child: GestureDetector(
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => FaqScreen(
//                 subCategories: subCat,
//                 categories: widget.category,
//                 appointment: widget.appointment,
//                 tapIndex: widget.tapIndex,
//                 userDetails: widget.userDetails,
//               ),
//             ),
//           );
//         },
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//                 spreadRadius: 2,
//                 blurRadius: 6,
//                 offset: Offset(2, 4),
//               ),
//             ],
//           ),
//           child: Padding(
//             padding: EdgeInsets.symmetric(
//                 vertical: 1.5.h, horizontal: responsive.isMobile ? 2.w : 1.w),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CommonNetworkImage(
//                   url: subCat.file ?? '',
//                   height: responsive.isMobile ? 4.h : 7.h,
//                 ),
//                 SizedBox(width: responsive.isMobile ? 3.w : 1.w),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         subCat.name ?? '',
//                         style: TextStyle(
//                           fontSize:
//                               responsive.isMobile ? fontSize16 : fontSize13,
//                           fontFamily: kFontMedium,
//                           color: gBlackColor,
//                         ),
//                       ),
//                       statusWidget("Weightage : ", subCat.weightage ?? ''),
//                       PointsDisplay(
//                         earnedPoints: subCat.totalEarnedPoints,
//                         possiblePoints: subCat.totalPossiblePoints,
//                         isCompleted: subCat.isCompleted,
//                         isSub: true,
//                       ),
//                     ],
//                   ),
//                 ),
//                 CheckStatusWidget(
//                   isCompleted: subCat.isCompleted ?? '',
//                   isSub: true,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
