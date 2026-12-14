import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/corrective_actions_model/corrective_actions_appointments_model.dart';
import '../../controllers/models/corrective_actions_model/corrective_actions_categories_model.dart';
import '../../controllers/providers/corrective_actions_provider.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../widgets/loading_indicator.dart';
import 'questions_screen.dart';

class CorrectiveActionsSubCategoryScreen extends StatefulWidget {
  final NcAppointments appointment;
  final Categories category;

  const CorrectiveActionsSubCategoryScreen({
    super.key,
    required this.appointment,
    required this.category,
  });

  @override
  State<CorrectiveActionsSubCategoryScreen> createState() =>
      _CorrectiveActionsSubCategoryScreenState();
}

class _CorrectiveActionsSubCategoryScreenState
    extends State<CorrectiveActionsSubCategoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<CorrectiveActionsProvider>(context, listen: false);

      provider.fetchSubCategories(
          context, widget.category.id ?? 0, widget.appointment.id ?? 0);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      body: Column(
        children: [
          CommonAppBar(
            title: widget.appointment.client?.name ?? '',
            subtitle: '${widget.category.name} • Sub Categories',
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Consumer<CorrectiveActionsProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading(LoadingType.subCategory)) {
                  return const Center(child: LoadingIndicator());
                }

                if (provider.subCategories.isEmpty) {
                  return const CommonEmptyState(
                    icon: Icons.account_tree_outlined,
                    title: 'No Sub Categories',
                    subText:
                        'No sub categories are available for this category.',
                  );
                }

                if (_animationController.status == AnimationStatus.dismissed) {
                  _animationController.forward();
                }

                return _buildSubCategoryList(provider);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubCategoryList(CorrectiveActionsProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        const double maxContentWidth = 1400;
        const double spacing = 16;

        final contentWidth =
            screenWidth > maxContentWidth ? maxContentWidth : screenWidth;

        int columns;

        if (contentWidth < 600) {
          columns = 1;
        } else if (contentWidth < 950) {
          columns = 2;
        } else {
          columns = 3;
        }

        final horizontalPadding = contentWidth < 600
            ? 16.0
            : contentWidth < 950
                ? 24.0
                : 28.0;

        final availableWidth = contentWidth - (horizontalPadding * 2);

        final cardWidth = columns == 1
            ? availableWidth
            : (availableWidth - (spacing * (columns - 1))) / columns;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 20, bottom: 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  alignment: WrapAlignment.start,
                  children: provider.subCategories.asMap().entries.map(
                    (entry) {
                      return SizedBox(
                        width: cardWidth,
                        child: _buildSubCategoryCard(entry.value, entry.key),
                      );
                    },
                  ).toList(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubCategoryCard(dynamic subCategory, int index) {
    final animation = CurvedAnimation(
      parent: _animationController,
      curve: Interval((index * 0.08).clamp(0.0, 0.7), 1.0,
          curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, 25 * (1 - animation.value)),
            child: child,
          ),
        );
      },
      child: _SubCategoryHoverCard(
        subCategory: subCategory,
        onTap: () {
          NavigationHelper.push(
            context,
            CorrectiveActionsQuestionsScreen(
              appointment: widget.appointment,
              category: widget.category,
              subCategory: subCategory,
            ),
          );
        },
      ),
    );
  }
}

class _SubCategoryHoverCard extends StatefulWidget {
  final dynamic subCategory;
  final VoidCallback onTap;

  const _SubCategoryHoverCard({
    required this.subCategory,
    required this.onTap,
  });

  @override
  State<_SubCategoryHoverCard> createState() => _SubCategoryHoverCardState();
}

class _SubCategoryHoverCardState extends State<_SubCategoryHoverCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final subCategory = widget.subCategory;

    final approved = subCategory.ncProgress?.approved ?? '0';
    final pending = subCategory.ncProgress?.pending ?? '0';
    final rejected = subCategory.ncProgress?.rejected ?? '0';

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;

        final bool compact = cardWidth < 320;
        final double imageSize = compact ? 42 : 52;
        final double horizontalPadding = compact ? 10 : 14;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            setState(() {
              _isHovering = true;
            });
          },
          onExit: (_) {
            setState(() {
              _isHovering = false;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(
              0,
              _isHovering ? -5 : 0,
              0,
            ),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _isHovering
                    ? primaryColor.withValues(alpha: 0.35)
                    : Colors.grey.withValues(alpha: 0.12),
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(
                    alpha: _isHovering ? 0.12 : 0.04,
                  ),
                  blurRadius: _isHovering ? 20 : 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: compact ? 10 : 14,
                  ),
                  child: Row(
                    children: [
                      // IMAGE
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: imageSize,
                        height: imageSize,
                        padding: const EdgeInsets.all(7),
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
                          imageUrl: subCategory.file ?? '',
                          height: imageSize,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // CONTENT
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              subCategory.name ?? 'Unnamed',
                              maxLines: compact ? 2 : 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: compact ? 10.dp : 11.5.dp,
                                fontWeight: FontWeight.w700,
                                color: gBlackColor,
                              ),
                            ),

                            SizedBox(
                              height: compact ? 6 : 8,
                            ),

                            // STATUS
                            Wrap(
                              spacing: compact ? 6 : 10,
                              runSpacing: 4,
                              children: [
                                _buildStatus(
                                  Icons.check_circle_outline,
                                  approved,
                                ),
                                _buildStatus(
                                  Icons.schedule_outlined,
                                  pending,
                                ),
                                _buildStatus(
                                  Icons.cancel_outlined,
                                  rejected,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // ARROW
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.all(
                          compact ? 6 : 8,
                        ),
                        decoration: BoxDecoration(
                          color: _isHovering
                              ? primaryColor.withValues(alpha: 0.14)
                              : primaryColor.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: compact ? 12 : 14,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatus(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 13.dp,
          color: primaryColor,
        ),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 8.5.dp,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
