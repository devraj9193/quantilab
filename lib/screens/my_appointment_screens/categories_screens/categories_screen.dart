import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:quantilab_web/utils/navigation_helper.dart';
import 'package:quantilab_web/widgets/loading_indicator.dart';
import 'package:slide_to_act/slide_to_act.dart';

import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/app_bar_widgets/common_search_bar.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/models/categories_model/categories_model.dart';
import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../controllers/providers/categories_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/internet_checker.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/permission_utils.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../widgets/categories_bar_chart.dart';
import '../widgets/categories_common_widget.dart';
import '../widgets/check_status_widget.dart';
import '../../../widgets/common_widgets.dart';
import '../appointment_details.dart';
import '../widgets/points_display.dart';
import 'answer_screens/answer_screen.dart';
import 'get_sample_reports_Screen.dart';
import 'sample_reports_screen.dart';
import 'sub_categories_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final Ongoing appointment;
  final bool isUpcoming;
  final UserDetails? userDetails;
  final int tapIndex;
  const CategoriesScreen({
    super.key,
    required this.appointment,
    this.isUpcoming = false,
    required this.tapIndex,
    this.userDetails,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final searchController = TextEditingController();
  bool isSearching = false;

  bool get isSearchActive => isSearching && searchController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    checkIfSaved();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CategoriesProvider>(context, listen: false);

      provider.fetchCategories(context, widget.appointment.checklistId ?? 0,
          widget.appointment.id ?? 0);

      searchController.addListener(() {
        Provider.of<CategoriesProvider>(context, listen: false)
            .searchCategories(searchController.text);
      });

      if (mounted) {
        _animationController.forward();
      }
    });
  }

  bool isSaved = false;
  bool isLoading = false;

  Future<void> saveChecklist() async {
    if (isSaved) {
      AppConfig()
          .showSnackBar(context, "✅ Checklist Already saved", isError: false);
      return;
    }

    setState(() => isLoading = true);

    final provider = Provider.of<CategoriesProvider>(context, listen: false);
    final checklistId = widget.appointment.checklistId!;
    final appointmentId = widget.appointment.id!;

    try {
      // Appointments
      await provider.fetchAppointments(context, fromSave: true);

      // 1. Categories
      await provider.fetchCategories(context, checklistId, appointmentId,
          fromSave: true);

      // 2. For each category → subcategories
      for (final cat in provider.categories) {
        await provider.fetchSubCategories(context, cat.id!, appointmentId,
            fromSave: true);

        // 3. For each subcategory → answers
        for (final sub in provider.subCategories) {
          await provider.fetchAnswers(context, sub.id!, appointmentId,
              fromSave: true);
        }
      }

      setState(() {
        isSaved = true;
      });
      AppConfig().showSnackBar(context, "✅ Checklist Stored successfully",
          isError: false);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> checkIfSaved() async {
    final provider = Provider.of<CategoriesProvider>(context, listen: false);
    final appointmentId = widget.appointment.id!;

    setState(() {
      isSaved = provider.isChecklistSaved(appointmentId);
    });
  }

  Future<void> _clearSaved() async {
    final appointmentId = widget.appointment.id!;

    final provider = Provider.of<CategoriesProvider>(context, listen: false);

    await provider.clearAuditCache(appointmentId);

    setState(() {
      isSaved = false;
    });
    AppConfig().showSnackBar(context, "🗑️ Saved data cleared", isError: false);
  }

  @override
  void dispose() {
    searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Widget animatedCategoryItem({required int index, required Widget child}) {
    final start = (index * 0.06).clamp(0.0, 0.75);
    final end = (start + 0.30).clamp(0.30, 1.0);

    final animation = CurvedAnimation(
      parent: _animationController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = animation.value;

        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 25 * (1 - value)),
            child: Transform.scale(scale: 0.94 + (0.06 * value), child: child),
          ),
        );
      },
    );
  }

  Widget _buildSamplesCard() {
    return _buildCommonCard(
      icon: Icons.science_rounded,
      title: 'Samples',
      iconColor: secondaryColor,
      onTap: () {
        debugPrint(
          "Appointment status : ${widget.appointment.status}",
        );

        if (widget.appointment.status == "completed") {
          NavigationHelper.push(
              context, GetSampleReportsScreen(appointment: widget.appointment));
        } else {
          NavigationHelper.push(
              context,
              SampleReportsScreen(
                  appointment: widget.appointment,
                  userDetails: widget.userDetails));
        }
      },
    );
  }

  Widget _buildCategoryCard(Categories category, ResponsiveHelper responsive) {
    final percentage =
        double.tryParse(category.totalPercentage?.toString() ?? '0') ?? 0;

    return _buildCommonCard(
      title: category.name ?? '',
      iconColor: primaryColor,
      imageUrl: category.file,
      status: category.isCompleted,
      points: PointsDisplay(
        earnedPoints: category.totalEarnedPoints,
        possiblePoints: category.totalPossiblePoints,
        totalPercentage: category.totalPercentage,
        backgroundColor: getColorFromPercentage(percentage),
        isCompleted: category.isCompleted,
        isOpacity: true,
      ),
      onTap: () {
        NavigationHelper.push(
            context,
            SubCategoriesScreen(
                category: category,
                appointment: widget.appointment,
                tapIndex: widget.tapIndex,
                userDetails: widget.userDetails));
      },
    );
  }

  Widget _buildCommonCard({
    required String title,
    required VoidCallback onTap,
    required Color iconColor,
    IconData? icon,
    String? imageUrl,
    String? status,
    Widget? points,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;

    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1000;

    final imageSize = isMobile
        ? 64.0
        : isTablet
            ? 72.0
            : 82.0;

    return _HoverCard(
      onTap: onTap,
      borderRadius: 20,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          children: [
            // ---------------------------------------------------------
            // IMAGE / ICON + STATUS
            // ---------------------------------------------------------
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: EdgeInsets.all(
                        isMobile ? 10 : 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            iconColor.withValues(alpha: 0.18),
                            iconColor.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SizedBox(
                        width: imageSize,
                        height: imageSize,
                        child: imageUrl != null && imageUrl.trim().isNotEmpty
                            ? ThumbnailView(
                                context: context,
                                imageUrl: imageUrl,
                                width: imageSize,
                                height: imageSize,
                                fit: BoxFit.contain,
                                borderRadius: 10,
                                enablePreview: false,
                                lazyLoad: false,
                              )
                            : Image(
                                image: AssetImage("assets/images/sample.png"),
                                width: imageSize,
                                height: imageSize,
                                fit: BoxFit.contain,
                              ),
                      ),
                    ),
                  ),

                  // Status only for category
                  if (status != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: CheckStatusWidget(
                        isCompleted: status,
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: isMobile ? 8 : 10),

            // ---------------------------------------------------------
            // TITLE
            // ---------------------------------------------------------
            SizedBox(
              height: isMobile ? 36 : 40,
              child: Center(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isMobile ? fontSize11 : fontSize12,
                    fontFamily: kFontMedium,
                    color: gBlackColor,
                    height: 1.25,
                  ),
                ),
              ),
            ),

            SizedBox(height: isMobile ? 6 : 8),

            // ---------------------------------------------------------
            // POINTS / VIEW ACTION
            // ---------------------------------------------------------
            if (points != null)
              points
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'View samples',
                    style: TextStyle(
                      fontSize: isMobile ? 9.dp : 10.dp,
                      fontFamily: kFontMedium,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: isMobile ? 13 : 14,
                    color: iconColor,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<CategoriesProvider>();

    final categories = provider.filteredCategories;
    final readonlyMode = PermissionUtils.isReadonly(widget.userDetails);

    final isMobile = responsive.isMobile;

    final screenWidth = MediaQuery.of(context).size.width;

    final crossAxisCount = screenWidth < 600
        ? 2
        : screenWidth < 900
            ? 3
            : screenWidth < 1300
                ? 4
                : 5;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: SafeArea(
          child: Column(
            children: [
              // ---------------------------------------------------------
              // COMMON APP BAR
              // ---------------------------------------------------------
              CommonAppBar(
                title: widget.appointment.client?.name ?? '',
                subtitle: 'Categories',
                onBack: () {
                  NavigationHelper.push(
                      context,
                      AppointmentDetails(
                          appointment: widget.appointment,
                          isUpcoming: widget.isUpcoming,
                          tapIndex: widget.tapIndex,
                          userDetails: widget.userDetails));
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!widget.isUpcoming)
                      IconButton(
                        tooltip: 'Answers',
                        onPressed: () {
                          NavigationHelper.push(context,
                              AnswerScreen(appointment: widget.appointment));
                        },
                        icon: Icon(
                          Icons.assignment_turned_in_outlined,
                          color: gBlackColor,
                          size: 3.h,
                        ),
                      ),
                    IconButton(
                      tooltip: 'Chart',
                      onPressed: () {
                        NavigationHelper.push(
                            context,
                            CategoriesBarChart(
                              appointment: widget.appointment,
                              categories: context
                                  .read<CategoriesProvider>()
                                  .filteredCategories,
                            ));
                      },
                      icon: Icon(
                        Icons.bar_chart_rounded,
                        color: gBlackColor,
                        size: 3.h,
                      ),
                    ),
                    IconButton(
                      tooltip: isSaved ? 'Saved Checklist' : 'Save Checklist',
                      onPressed: () async {
                        final isOnline = await NetworkUtils.isOnline();

                        if (isOnline) {
                          saveChecklist();
                        } else {
                          AppConfig().showSnackBar(
                            context,
                            "You're offline, cannot save checklist",
                            isError: true,
                          );
                        }
                      },
                      onLongPress: () async {
                        if (await NetworkUtils.isOnline()) {
                          _clearSaved();
                        }
                      },
                      icon: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: gBlackColor,
                              size: 3.h,
                            ),
                    ),
                    isSearching
                        ? IconButton(
                            tooltip: 'Close Search',
                            onPressed: () {
                              searchController.clear();
                              Provider.of<CategoriesProvider>(
                                context,
                                listen: false,
                              ).clearSearch();

                              setState(() {
                                isSearching = false;
                              });
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              color: gBlackColor,
                              size: 3.h,
                            ),
                          )
                        : IconButton(
                            tooltip: 'Search',
                            onPressed: () {
                              setState(() {
                                isSearching = true;
                              });
                            },
                            icon: Icon(
                              Icons.search_rounded,
                              color: gBlackColor,
                              size: 3.h,
                            ),
                          ),
                  ],
                ),
              ),
              // ---------------------------------------------------------
              // SEARCH
              // ---------------------------------------------------------
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return SizeTransition(
                    sizeFactor: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: isSearching
                    ? Padding(
                        key: const ValueKey('search'),
                        padding: EdgeInsets.only(
                            left: isMobile ? 3.w : 5.w,
                            right: isMobile ? 3.w : 5.w,
                            top: 2.h),
                        child: CommonSearchBar(
                          controller: searchController,
                          hintText: 'Search categories...',
                          autoFocus: true,
                          width: 100,
                          onChanged: (value) {
                            Provider.of<CategoriesProvider>(context,
                                    listen: false)
                                .searchCategories(value);

                            setState(() {});

                            _animationController
                              ..reset()
                              ..forward();
                          },
                          onClear: () {
                            searchController.clear();

                            Provider.of<CategoriesProvider>(context,
                                    listen: false)
                                .clearSearch();

                            setState(() {});

                            _animationController
                              ..reset()
                              ..forward();
                          },
                        ),
                      )
                    : SizedBox(key: ValueKey('no-search')),
              ),
              // ---------------------------------------------------------
              // CONTENT
              // ---------------------------------------------------------
              Expanded(
                child: isLoading
                    ? Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Opacity(
                                opacity: value.clamp(0.0, 1.0),
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.all(24),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 22,
                            ),
                            decoration: BoxDecoration(
                              color: gWhiteColor,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: gGreyColor.withAlpha(
                                  AlphaHelper.fromOpacity(0.12),
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: gBlackColor.withAlpha(
                                    AlphaHelper.fromOpacity(0.06),
                                  ),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withAlpha(
                                      AlphaHelper.fromOpacity(0.10),
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.cloud_download_rounded,
                                    size: 32,
                                    color: primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Preparing Offline Checklist',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: fontSize15,
                                    fontFamily: kFontMedium,
                                    color: gBlackColor,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  'Fetching categories for offline work…',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: fontSize11,
                                    fontFamily: kFontBook,
                                    color: gHintTextColor,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                LoadingIndicator()
                              ],
                            ),
                          ),
                        ),
                      )
                    : provider.isLoading
                        ? Center(child: LoadingIndicator())
                        : RefreshIndicator(
                            color: primaryColor,
                            onRefresh: () async {
                              await provider.fetchCategories(
                                context,
                                widget.appointment.checklistId ?? 0,
                                widget.appointment.id ?? 0,
                              );

                              if (mounted) {
                                _animationController
                                  ..reset()
                                  ..forward();
                              }
                            },
                            child: categories.isEmpty
                                ? ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.65,
                                        child: CommonEmptyState(
                                          icon: isSearchActive
                                              ? Icons.search_off_rounded
                                              : Icons.category_outlined,
                                          title: isSearchActive
                                              ? 'No Categories Found'
                                              : 'No Categories Available',
                                          subText: isSearchActive
                                              ? 'Try searching with a different category name.'
                                              : 'There are no categories available for this checklist.',
                                        ),
                                      ),
                                    ],
                                  )
                                : CustomScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    slivers: [
                                      SliverPadding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: isMobile ? 3.w : 5.w,
                                            vertical: 3.h),
                                        sliver: SliverGrid(
                                          delegate: SliverChildBuilderDelegate(
                                            (context, index) {
                                              final hasSamples = widget
                                                      .appointment.withSample ==
                                                  "1";

                                              if (!isSearchActive &&
                                                  index == 0 &&
                                                  hasSamples) {
                                                return animatedCategoryItem(
                                                  index: index,
                                                  child: _buildSamplesCard(),
                                                );
                                              }

                                              final actualIndex = isSearchActive
                                                  ? index
                                                  : index -
                                                      (hasSamples ? 1 : 0);

                                              final category =
                                                  categories[actualIndex];

                                              return animatedCategoryItem(
                                                index: index,
                                                child: _buildCategoryCard(
                                                  category,
                                                  responsive,
                                                ),
                                              );
                                            },
                                            childCount: isSearchActive
                                                ? categories.length
                                                : categories.length +
                                                    (widget.appointment
                                                                .withSample ==
                                                            "1"
                                                        ? 1
                                                        : 0),
                                          ),
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: crossAxisCount,
                                            crossAxisSpacing:
                                                screenWidth < 600 ? 12 : 16,
                                            mainAxisSpacing:
                                                screenWidth < 600 ? 12 : 16,

                                            // Card automatically adapts to screen size
                                            childAspectRatio: screenWidth < 600
                                                ? 0.82
                                                : screenWidth < 900
                                                    ? 0.90
                                                    : 0.95,
                                          ),
                                        ),
                                      ),

                                      // -------------------------------------------------
                                      // MARK AS COMPLETED
                                      // -------------------------------------------------
                                      if (!readonlyMode &&
                                          widget.appointment.status !=
                                              "completed" &&
                                          !isSearchActive &&
                                          categories.isNotEmpty &&
                                          categories.every(
                                              (e) => e.isCompleted == "2"))
                                        SliverToBoxAdapter(
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal:
                                                    isMobile ? 3.w : 5.w,
                                                vertical: 3.h),
                                            child: SlideAction(
                                              borderRadius: 50,
                                              elevation: 4,
                                              innerColor: primaryColor,
                                              outerColor: gBgColor,
                                              sliderButtonIcon: Icon(
                                                Icons.arrow_forward_ios_rounded,
                                                color: gWhiteColor,
                                                size: 16,
                                              ),
                                              text:
                                                  "Slide to Mark As Completed",
                                              textStyle: TextStyle(
                                                color: gBlackColor,
                                                fontFamily: fontBold,
                                                fontSize: fontSize13,
                                              ),
                                              onSubmit: () {
                                                showConfirmationPopup();
                                                return null;
                                              },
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

  void showConfirmationPopup() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Complete Audit',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Consumer<CategoriesProvider>(
          builder: (context, provider, _) {
            final isLoading = provider.isComplete;

            return Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 380,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.checklist_rounded,
                          size: 34,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Title
                      Text(
                        'Complete Audit?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize18,
                          fontFamily: kFontBold,
                          color: gBlackColor,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Description
                      Text(
                        'Are you sure you want to mark this audit as completed?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize12,
                          fontFamily: kFontBook,
                          color: gHintTextColor,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'This action cannot be reversed.',
                                style: TextStyle(
                                  fontSize: fontSize10,
                                  fontFamily: kFontMedium,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                side: BorderSide(
                                  color: gGreyColor.withValues(alpha: 0.25),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: fontSize12,
                                  fontFamily: kFontMedium,
                                  color: gBlackColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      final jsonData = {
                                        "appointment_id": widget.appointment.id,
                                      };

                                      await provider.submitCompleteAudit(
                                        context,
                                        jsonData,
                                        tapIndex: widget.tapIndex,
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                disabledBackgroundColor:
                                    primaryColor.withValues(alpha: 0.6),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: buildThreeBounceIndicator(
                                        color: gWhiteColor,
                                      ),
                                    )
                                  : Text(
                                      'Complete',
                                      style: TextStyle(
                                        fontSize: fontSize12,
                                        fontFamily: kFontMedium,
                                        color: gWhiteColor,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      transitionBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.85,
                end: 1.0,
              ).animate(curvedAnimation),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double borderRadius;

  const _HoverCard({
    required this.child,
    required this.onTap,
    this.borderRadius = 20,
  });

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()
            ..translate(
              0.0,
              isHovered ? -5.0 : 0.0,
            )
            ..scale(
              isHovered ? 1.015 : 1.0,
            ),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(
              widget.borderRadius,
            ),
            border: Border.all(
              color: isHovered
                  ? primaryColor.withValues(alpha: 0.25)
                  : gGreyColor.withAlpha(
                      AlphaHelper.fromOpacity(0.12),
                    ),
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? primaryColor.withValues(alpha: 0.14)
                    : gBlackColor.withAlpha(
                        AlphaHelper.fromOpacity(0.06),
                      ),
                blurRadius: isHovered ? 24 : 18,
                spreadRadius: isHovered ? 1 : 0,
                offset: Offset(
                  0,
                  isHovered ? 12 : 8,
                ),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
