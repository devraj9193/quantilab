import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:sidebarx/sidebarx.dart';

import '../../utils/constants.dart';
import '../utils/app_config.dart';
import '../utils/opacity_to_alpha.dart';
import '../utils/responsive_helper.dart';
import 'controllers/models/auth_models/login_model.dart';
import 'screens/about_us_screens/about_us_screen.dart';
import 'screens/contact_us_screens/contact_us_screen.dart';
import 'screens/corrective_actions_screens/corrective_actions_screen.dart';
import 'screens/my_appointment_screens/my_appointments.dart';
import 'screens/profile_screens/profile_screen.dart';
import 'utils/logged_in_member_local_storage.dart';
import 'widgets/app_bar_widgets/dashboard_app_bar.dart';
import 'widgets/common_divider.dart';

class DashboardScreen extends StatefulWidget {
  final int initialIndex;
  final int? tapIndex;

  const DashboardScreen({super.key, this.initialIndex = 0, this.tapIndex});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  SidebarXController? _controller;
  final _key = GlobalKey<ScaffoldState>();
  UserDetails? userDetails;
  final pref = AppConfig().preferences;

  @override
  void initState() {
    super.initState();
    loadUser();
    _controller =
        SidebarXController(selectedIndex: widget.initialIndex, extended: false);
    _controller!.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> loadUser() async {
    final prefs = pref;
    final userString = prefs?.getString(LoggedInMemberLocalStorage.isUser);
    if (userString == null) return;
    try {
      final Map<String, dynamic> userMap =
          jsonDecode(userString) as Map<String, dynamic>;
      userDetails = UserDetails.fromJson(userMap);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("User parse error: $e");
    }
  }

  final List<String> dashboardTitles = [
    'My Appointments',
    'Corrective Actions',
    'Contact Us',
    'About Us',
    'Profile',
  ];

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return MyAppointments(
            initialIndex: widget.tapIndex ?? 0, userDetails: userDetails);
      case 1:
        return CorrectiveActionsScreen(
            initialIndex: widget.tapIndex ?? 0, userDetails: userDetails);
      case 2:
        return const ContactUsScreen();
      case 3:
        return const AboutUsScreen();
      case 4:
        return ProfileScreen(userDetails: userDetails);
      default:
        return MyAppointments(
            initialIndex: widget.tapIndex ?? 0, userDetails: userDetails);
    }
  }

  void _onSidebarItemSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/my-appointments/ongoing');
        break;

      case 1:
        context.go('/corrective-actions/pending');
        break;

      case 2:
        context.go('/contact-us');
        break;

      case 3:
        context.go('/about-us');
        break;

      case 4:
        context.go('/profile');

        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      key: _key,
      backgroundColor: gWhiteColor,
      appBar: responsive.isMobile
          ? AppBar(
              backgroundColor: gWhiteColor,
              titleSpacing: 0,
              leading: InkWell(
                onTap: () {
                  _key.currentState?.openDrawer();
                },
                child: const Icon(Icons.menu),
              ),
              title: Text(
                dashboardTitles[_controller!.selectedIndex],
                style: TextStyle(
                  fontSize: fontSize15,
                  fontFamily: fontBold,
                  color: gBlackColor,
                ),
              ),
            )
          : null,
      drawer: responsive.isMobile
          ? ExampleSidebarX(
              titles: dashboardTitles,
              controller: _controller!,
              onItemSelected: () {
                Navigator.of(context).pop();
              },
              onNavigate: (index) {
                _onSidebarItemSelected(context, index);
              },
            )
          : null,
      body: responsive.isMobile
          ? Column(
              children: [
                Container(
                  color: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  height: 1.5,
                  width: double.maxFinite,
                ),
                Expanded(
                  child: _buildPage(_controller!.selectedIndex),
                ),
              ],
            )
          : Row(
              children: [
                ExampleSidebarX(
                  controller: _controller!,
                  titles: dashboardTitles,
                  onNavigate: (index) {
                    _onSidebarItemSelected(context, index);
                  },
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: gBgColor,
                      border: Border(
                        left: BorderSide(
                          color: kLineColor
                              .withAlpha(AlphaHelper.fromOpacity(0.2)),
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DashboardAppBar(
                          title: dashboardTitles[_controller!.selectedIndex],
                          isDrawer: true,
                          onDrawerTap: () {
                            _controller?.setExtended(!_controller!.extended);
                          },
                        ),
                        Expanded(
                          child: _buildPage(_controller!.selectedIndex),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class ExampleSidebarX extends StatelessWidget {
  final SidebarXController _controller;
  final VoidCallback? onItemSelected;
  final ValueChanged<int>? onNavigate;
  final List<String> titles;

  const ExampleSidebarX(
      {super.key,
      required SidebarXController controller,
      this.onItemSelected,
      this.onNavigate,
      required this.titles})
      : _controller = controller;

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    final mobileDesign = responsive.isMobile || responsive.isTablet;

    final List<IconData> icons = [
      Icons.event_note_outlined,       // My Appointments
      Icons.fact_check_outlined,       // Corrective Actions
      Icons.contact_mail_outlined,     // Contact Us
      Icons.info_outline,              // About Us
      Icons.person_outline,            // Profile
    ];

    return SidebarX(
      controller: _controller,
      theme: SidebarXTheme(
        itemMargin: EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
        selectedItemMargin:
            EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(mobileDesign ? 8 : 0),
          boxShadow: mobileDesign
              ? [
                  BoxShadow(
                    color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
                    blurRadius: 12,
                    offset: const Offset(4, 4),
                  ),
                ]
              : [],
        ),
        hoverColor: gBgColor,
        textStyle: TextStyle(
          color: gBlackColor,
          fontSize: fontSize11,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        selectedTextStyle: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize13,
          fontFamily: fontBold,
          overflow: TextOverflow.ellipsis,
        ),
        hoverTextStyle: TextStyle(
          color: primaryColor,
          fontSize: fontSize13,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        itemTextPadding: EdgeInsets.only(left: 1.w),
        selectedItemTextPadding: EdgeInsets.only(left: 1.w),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: gWhiteColor),
        ),
        selectedItemDecoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        iconTheme: const IconThemeData(color: gBlackColor),
        selectedIconTheme: const IconThemeData(color: gWhiteColor),
      ),
      extendedTheme: SidebarXTheme(width: mobileDesign ? 50.w : 20.w),
      footerDivider: const CommonDivider(),
      headerBuilder: (context, extended) {
        return Padding(
          padding: EdgeInsets.only(top: 2.h, bottom: 3.h),
          child: Image.asset(
            extended ? 'assets/images/logo1.png' : 'assets/images/logo2.png',
            height: extended ? 6.h : 5.h,
          ),
        );
      },
      items: List.generate(
        titles.length,
        (index) {
          return SidebarXItem(
            iconBuilder: (isSelected, isHovered) {
              final color = isSelected
                  ? gWhiteColor
                  : isHovered
                      ? primaryColor
                      : gBlackColor;
              Widget iconWidget = Icon(icons[index], color: color, size: 2.5.h);
              if (!_controller.extended) {
                iconWidget = Tooltip(message: titles[index], child: iconWidget);
              }

              return iconWidget;
            },
            label: titles[index],
            onTap: () {
              _controller.selectIndex(index);
              onNavigate?.call(index);
              onItemSelected?.call();
            },
          );
        },
      ),
    );
  }
}
