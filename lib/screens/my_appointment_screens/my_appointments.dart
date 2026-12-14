import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/models/categories_model/get_appointments_model.dart';
import '../../controllers/providers/categories_provider.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/common_drop_down.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/loading_indicator.dart';
import 'widgets/appointment_card.dart';
import 'appointment_details.dart';
import 'points_screen.dart';
import 'reports_pdf_view_screen.dart';
import 'widgets/categories_common_widget.dart';

class MyAppointments extends StatefulWidget {
  final int initialIndex;
  final UserDetails? userDetails;

  const MyAppointments({
    super.key,
    required this.initialIndex,
    this.userDetails,
  });

  @override
  State<MyAppointments> createState() => _MyAppointmentsState();
}

class _MyAppointmentsState extends State<MyAppointments>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> statuses = ['ongoing', 'Upcoming', 'Completed'];

  String selectedStatus = "Upcoming";

  final Map<int, String?> selectedClientByTab = {0: null, 1: null, 2: null};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Provider.of<CategoriesProvider>(context, listen: false)
          .fetchAppointments(context);
    });

    _tabController = TabController(
        length: statuses.length,
        vsync: this,
        initialIndex: widget.initialIndex);

    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      return;
    }

    if (!mounted) return;

    setState(() {
      selectedStatus = statuses[_tabController.index];
    });

    switch (_tabController.index) {
      case 0:
        context.go('/my-appointments/ongoing');
        break;

      case 1:
        context.go('/my-appointments/upcoming');
        break;

      case 2:
        context.go('/my-appointments/completed');
        break;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CategoriesProvider>(context);

    final responsive = ScreenSizeHelper(context);

    return provider.isAppointmentsLoading
        ? const LoadingIndicator()
        : Column(
            children: [
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    buildLists(
                      provider.ongoing,
                      isOnGoing: true,
                      tapIndex: 0,
                      responsive: responsive,
                    ),
                    buildLists(
                      provider.upcoming,
                      isUpcoming: true,
                      tapIndex: 1,
                      responsive: responsive,
                    ),
                    buildLists(
                      provider.completed,
                      tapIndex: 2,
                      responsive: responsive,
                    ),
                  ],
                ),
              ),
            ],
          );
  }

  Widget _buildTabBar() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: gWhiteColor,
        border: Border(
          bottom: BorderSide(
            color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
            width: 2,
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 1.w),
          _buildCustomTab("Ongoing", 0),
          _buildCustomTab("Upcoming", 1),
          _buildCustomTab("Completed", 2),
        ],
      ),
    );
  }

  Widget _buildCustomTab(String text, int index) {
    final bool isSelected = _tabController.index == index;
    return HoverTab(
      text: text,
      isSelected: isSelected,
      onTap: () {
        _tabController.animateTo(index);
      },
    );
  }

  Widget buildLists(List<Ongoing> list,
      {bool isOnGoing = false,
      bool isUpcoming = false,
      required int tapIndex,
      ScreenSizeHelper? responsive}) {
    final provider = Provider.of<CategoriesProvider>(context, listen: false);

    final clientNames = list
        .map((e) => e.client?.name ?? '')
        .toSet()
        .where((e) => e.isNotEmpty)
        .toList()
      ..sort();

    clientNames.insert(0, 'All');

    final selectedName = selectedClientByTab[tapIndex];

    final filteredList = selectedName == null || selectedName == 'All'
        ? list
        : list.where((e) => e.client?.name == selectedName).toList();

    if (filteredList.isEmpty) {
      if (isOnGoing) {
        return const CommonEmptyState(
          icon: Icons.event_available_rounded,
          title: 'No Ongoing Appointments',
          subText: 'You currently have no ongoing appointments.',
        );
      }

      if (isUpcoming) {
        return const CommonEmptyState(
          icon: Icons.event_note_rounded,
          title: 'No Upcoming Appointments',
          subText: 'There are no upcoming appointments scheduled.',
        );
      }

      return const CommonEmptyState(
        icon: Icons.task_alt_rounded,
        title: 'No Completed Appointments',
        subText: 'You have no completed appointments yet.',
      );
    }

    return RefreshIndicator(
      color: primaryColor,
      backgroundColor: gWhiteColor,
      onRefresh: () async {
        await provider.fetchAppointments(context);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
            horizontal: responsive!.isMobile ? 4.w : 3.w, vertical: 1.5.h),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: responsive.isMobile ? 50.w : 220,
              child: CommonDropdown(
                label: '',
                value: selectedName ?? 'All',
                priority: clientNames,
                isFullBorder: true,
                showCheckIcon: false,
                onChanged: (value) {
                  setState(() {
                    selectedClientByTab[tapIndex] =
                        value == 'All' ? null : value;
                  });
                },
                validator: (_) => null,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          ..._buildGroupedList(
            filteredList,
            isOnGoing,
            isUpcoming,
            tapIndex,
            responsive: responsive,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedList(
      List<Ongoing> list, bool isOnGoing, bool isUpcoming, int tapIndex,
      {ScreenSizeHelper? responsive}) {
    final grouped = <String, List<Ongoing>>{};

    for (final item in list) {
      final date = item.date ?? 'Unknown Date';
      grouped.putIfAbsent(date, () => []).add(item);
    }

    int animationIndex = 0;

    return grouped.entries.map((entry) {
      return Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // DATE - NO FIXED WIDTH
            if (!isOnGoing)
              IntrinsicWidth(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 1.h,
                    right: 2.w,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 4,
                        height: 25,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      SizedBox(width: 0.8.w),
                      Text(
                        formatDate(entry.key),
                        style: TextStyle(
                          fontSize: fontSize15,
                          fontFamily: fontBold,
                          color: gBlackColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // CARDS - REMAINING SPACE
            Expanded(
              child: Column(
                children: entry.value.map((appointment) {
                  final currentIndex = animationIndex++;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 1.2.h),
                    child: _buildAnimatedAppointment(
                      appointment,
                      isUpcoming,
                      tapIndex,
                      responsive!,
                      currentIndex,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildAnimatedAppointment(Ongoing appointment, bool isUpcoming,
      int tapIndex, ScreenSizeHelper responsive, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: CommonAppointmentCard(
        clientName: appointment.client?.name,
        clientLogo: appointment.client?.logo,
        auditorName: _getRoleBasedAuditorName(appointment),
        appointmentType: appointment.aptType,
        date: formattedDate(appointment.date ?? ''),
        duration: appointment.auditDuration,
        isPast: isUpcoming && isPastDate(appointment.date),
        isCompleted: appointment.status == "completed",
        onTap: () {
          _openAppointmentDetails(appointment, isUpcoming, tapIndex);
        },
        bottomAction: appointment.status == "completed"
            ? _buildCompletedActions(appointment, responsive)
            : _buildViewAction(appointment, isUpcoming, tapIndex, responsive),
      ),
    );
  }

  String? _getRoleBasedAuditorName(Ongoing appointment) {
    return appointment.auditorName;
  }

  void _openAppointmentDetails(
      Ongoing appointment, bool isUpcoming, int tapIndex) {
    NavigationHelper.push(
        context,
        AppointmentDetails(
            appointment: appointment,
            isUpcoming: isUpcoming,
            userDetails: widget.userDetails,
            tapIndex: tapIndex));
  }

  Widget _buildViewAction(Ongoing appointment, bool isUpcoming, int tapIndex,
      ScreenSizeHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 4.w : 22, vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'View Details',
            style: TextStyle(
              color: primaryColor,
              fontSize: fontSize11,
              fontFamily: fontMedium,
            ),
          ),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: primaryColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.arrow_forward_rounded,
                color: primaryColor, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedActions(
      Ongoing appointment, ScreenSizeHelper responsive) {
    final hasReport = appointment.report?.isNotEmpty == true;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 4.w : 22, vertical: 0.8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (hasReport)
            _buildActionButton(
              icon: Icons.picture_as_pdf_rounded,
              text: 'Reports',
              onTap: () {
                NavigationHelper.push(
                    context, ReportsPdfViewScreen(apt: appointment));
              },
            ),
          if (hasReport)
            Container(
              height: 24,
              width: 1,
              margin: EdgeInsets.symmetric(horizontal: 1.5.w),
              color: borderColor,
            ),
          _buildActionButton(
            icon: Icons.analytics_rounded,
            text: 'Points',
            onTap: () {
              NavigationHelper.push(context, PointsScreen(apt: appointment));
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACTION BUTTON
  // ============================================================

  Widget _buildActionButton(
      {required IconData icon,
      required String text,
      required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: primaryColor, size: 17),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                color: primaryColor,
                fontSize: fontSize11,
                fontFamily: fontMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PAST DATE
  // ============================================================

  bool isPastDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) {
      return false;
    }

    try {
      final date = DateTime.parse(dateStr);

      final now = DateTime.now();

      return date.isBefore(
        DateTime(now.year, now.month, now.day),
      );
    } catch (_) {
      return false;
    }
  }
}

// ================================================================
// HOVER TAB
// ================================================================

class HoverTab extends StatefulWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const HoverTab(
      {super.key,
      required this.text,
      required this.isSelected,
      required this.onTap});

  @override
  State<HoverTab> createState() => HoverTabState();
}

class HoverTabState extends State<HoverTab> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool showHover = isHovered && !widget.isSelected;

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
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? primaryColor
                : showHover
                    ? gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.12))
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.text,
            style: TextStyle(
              fontFamily: widget.isSelected ? fontMedium : fontBook,
              fontSize: widget.isSelected ? fontSize13 : fontSize11,
              color: widget.isSelected ? gWhiteColor : gHintTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
