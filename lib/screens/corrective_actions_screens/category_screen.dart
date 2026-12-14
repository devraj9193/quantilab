import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:quantilab_web/utils/navigation_helper.dart';

import '../../controllers/models/corrective_actions_model/corrective_actions_appointments_model.dart';
import '../../controllers/models/corrective_actions_model/corrective_actions_categories_model.dart';
import '../../controllers/providers/corrective_actions_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../widgets/loading_indicator.dart';
import 'sub_category_screen.dart';

class CorrectiveActionsCategoryScreen extends StatefulWidget {
  final NcAppointments appointment;

  const CorrectiveActionsCategoryScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<CorrectiveActionsCategoryScreen> createState() =>
      _CorrectiveActionsCategoryScreenState();
}

class _CorrectiveActionsCategoryScreenState
    extends State<CorrectiveActionsCategoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CorrectiveActionsProvider>(context, listen: false)
          .fetchCategories(context, widget.appointment.checklistId ?? 0,
              widget.appointment.id ?? 0);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CorrectiveActionsProvider>(context);

    return Scaffold(
      backgroundColor: gBgColor,
      body: Column(
        children: [
          CommonAppBar(
            title: widget.appointment.client?.name ?? '',
            subtitle: 'Categories',
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: provider.isLoading(LoadingType.category)
                ? const LoadingIndicator()
                : _buildCategoryList(provider.categories),
          ),
        ],
      ),
    );
  }

  /// =================================================
  /// CATEGORY LIST
  /// =================================================

  Widget _buildCategoryList(List<Categories> categories) {
    if (categories.isEmpty) {
      return const CommonEmptyState(
        icon: Icons.category_outlined,
        title: 'No Categories Found',
        subText: 'There are no corrective action categories available.',
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(2.w, 2.h, 2.w, 3.h),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return _AnimatedCategoryCard(
            category: categories[index],
            index: index,
            appointment: widget.appointment);
      },
    );
  }
}

/// =================================================
/// ANIMATED CATEGORY CARD
/// =================================================

class _AnimatedCategoryCard extends StatefulWidget {
  final Categories category;
  final int index;
  final NcAppointments appointment;

  const _AnimatedCategoryCard({
    required this.category,
    required this.index,
    required this.appointment,
  });

  @override
  State<_AnimatedCategoryCard> createState() => _AnimatedCategoryCardState();
}

class _AnimatedCategoryCardState extends State<_AnimatedCategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    Future.delayed(
      Duration(milliseconds: widget.index * 80),
      () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final progress = category.ncProgress;

    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutCubic,
          ),
        ),
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _isHovered = true);
          },
          onExit: (_) {
            setState(() => _isHovered = false);
          },
          child: InkWell(
            onTap: () {
              NavigationHelper.push(
                context,
                CorrectiveActionsSubCategoryScreen(
                  appointment: widget.appointment,
                  category: widget.category,
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              margin: EdgeInsets.only(bottom: 1.5.h),
              transform: Matrix4.translationValues(
                0,
                _isHovered ? -3 : 0,
                0,
              ),
              padding: EdgeInsets.all(1.4.w),
              decoration: BoxDecoration(
                color: gWhiteColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isHovered
                      ? primaryColor.withValues(alpha: 0.35)
                      : Colors.grey.shade200,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: _isHovered ? 0.10 : 0.04,
                    ),
                    blurRadius: _isHovered ? 18 : 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryColor.withValues(alpha: 0.18),
                          primaryColor.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ThumbnailView(
                      context: context,
                      imageUrl: category.file ?? '',
                      height: 6.h,
                    ),
                  ),
                  SizedBox(width: 1.2.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name ?? 'Unnamed Category',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.dp,
                            fontWeight: FontWeight.w700,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.6.h),
                        Row(
                          children: [
                            _buildMiniStatus(
                              Icons.check_circle_outline,
                              'Approved',
                              progress?.approved ?? '0',
                              Colors.green,
                            ),
                            SizedBox(width: 1.w),
                            _buildMiniStatus(
                              Icons.pending_outlined,
                              'Pending',
                              progress?.pending ?? '0',
                              Colors.orange,
                            ),
                            SizedBox(width: 1.w),
                            _buildMiniStatus(
                              Icons.cancel_outlined,
                              'Rejected',
                              progress?.rejected ?? '0',
                              Colors.redAccent,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15.dp,
                    color: _isHovered ? primaryColor : Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStatus(
      IconData icon, String title, String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 0.6.w, vertical: 0.35.h),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.dp, color: color),
          SizedBox(width: 0.3.w),
          Text(
            '$title: $value',
            style: TextStyle(
              fontSize: 8.dp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
