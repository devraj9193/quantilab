import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../utils/app_config.dart';
import '../../utils/constants.dart';
import '../../utils/logged_in_member_local_storage.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/common_app_bar_widget.dart';
import '../about_us_screens/about_us_screen.dart';
import '../contact_us_screens/contact_us_screen.dart';
import '../my_appointment_screens/my_appointments.dart';
import '../profile_screens/logout_screens/logout_screen.dart';
import '../profile_screens/profile_screen.dart';

class HomeScreens extends StatefulWidget {
  final int initialIndex;
  final int? tapIndex;
  const HomeScreens({
    super.key,
    this.initialIndex = 0, this.tapIndex,
  });

  @override
  State<HomeScreens> createState() => _HomeScreensState();
}

class _HomeScreensState extends State<HomeScreens> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  UserDetails? userDetails;
  final pref = AppConfig().preferences;

  @override
  void initState() {
    super.initState();
    loadUser();
    _selectedIndex = widget.initialIndex;
  }

  void loadUser() async {
    final userString = pref?.getString(LoggedInMemberLocalStorage.isUser);
    if (userString != null) {
      final userMap = jsonDecode(userString);
      userDetails = UserDetails.fromJson(userMap);
      setState(() {});
    }
  }

  void _onDrawerItemTapped(int index) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    final responsive = ResponsiveHelper(context);

    final List<Widget> screens = [
      MyAppointments(initialIndex: widget.tapIndex ?? 0, userDetails: userDetails),
      ProfileScreen(userDetails: userDetails),
      const ContactUsScreen(),
      const AboutUsScreen(),
      LogoutScreen(userDetails: userDetails),
    ];

    return PopScope(
      canPop: false,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: gWhiteColor,
        appBar: CommonAppBarWidget(
          showBack: false,
          showLogo: true,
          showDrawer: true,
          onDrawerTap: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        drawer: SizedBox(
          width: responsive.isMobile ? 60.w : 25.w,
          child: Drawer(
            backgroundColor: gWhiteColor,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(left: responsive.isMobile ? 4.w : 1.w, top: 3.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset("assets/images/logo1.png", height: responsive.isMobile ? 4.h : 6.h),
                        Padding(
                          padding: EdgeInsets.only(right: responsive.isMobile ? 0.w : 1.w),
                          child: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    _buildDrawerItem('My Appointments', 0),
                    _buildDrawerItem('Profile', 1),
                    _buildDrawerItem('Contact Us', 2),
                    _buildDrawerItem('About Us', 3),
                    _buildDrawerItem('Logout', 4),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: responsive.isMobile ? 0 : 28.w),
          child : screens[_selectedIndex],),
      ),
    );
  }

  Widget _buildDrawerItem(String title, int index) {
    final isSelected = _selectedIndex == index;
    final responsive = ResponsiveHelper(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: responsive.isMobile ?2.w : 1.w),
      child: GestureDetector(
        onTap: () => _onDrawerItemTapped(index),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? gBlackColor : primaryColor,
            fontFamily: isSelected ? kFontMedium : kFontBook,
            fontSize: fontSize18,
          ),
        ),
      ),
    );
  }
}


// class _HomeScreenState extends State<HomeScreen> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   int _selectedIndex = 0;
//
//   final pref = AppConfig().preferences;
//   UserDetails? userDetails;
//
//   void loadUser() async {
//     final userString = pref?.getString(AppConfig.isUser);
//     debugPrint("Stored User JSON: $userString"); // ✅ Debug
//
//     if (userString != null) {
//       final userMap = jsonDecode(userString);
//       userDetails = UserDetails.fromJson(userMap);
//       debugPrint("Loaded User: ${userDetails?.name}, ${userDetails?.gender}");
//     }
//     setState(() {});
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loadUser();
//     setState(() {
//       _selectedIndex = widget.initialIndex;
//     });
//   }
//
//   void _onDrawerItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//     Navigator.pop(context); // Close the drawer
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final List<Widget> screens = [
//       MyAppointments(initialIndex: widget.tapIndex ?? 0,userDetails: userDetails),
//       ProfileScreen(userDetails: userDetails),
//       ContactUsScreen(),
//       AboutUsScreen(),
//       LogoutScreen(userDetails: userDetails),
//     ];
//     return WillPopScope(
//       onWillPop: _onWillPop,
//       child: Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: gWhiteColor,
//         appBar: backButtonWidget(
//           func: () {
//             Navigator.pop(context);
//           },
//           color: gBlackColor,
//           isDrawer: true,
//           drawerFunc: () {
//             _scaffoldKey.currentState?.openDrawer(); // Open from right side
//           },
//         ),
//         drawer: SizedBox(
//           width: 60.w,
//           child: Drawer(
//             backgroundColor: gWhiteColor,
//             child: SafeArea(
//               child: Padding(
//                 padding: EdgeInsets.only(left: 4.w, top: 3.h),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Image(
//                           image: const AssetImage("assets/images/logo1.png"),
//                           height: 4.h,
//                           fit: BoxFit.contain,
//                         ),
//                         IconButton(
//                           icon: Icon(Icons.close),
//                           onPressed: () {
//                             Navigator.of(context).pop();
//                           },
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 3.h),
//                     drawerText(
//                       isSelected: _selectedIndex == 0,
//                       title: 'My Appointments',
//                       func: () => _onDrawerItemTapped(0),
//                     ),
//                     // drawerText(
//                     //   isSelected: _selectedIndex == 1,
//                     //   title: 'Home',
//                     //   func: () => _onDrawerItemTapped(1),
//                     // ),
//                     drawerText(
//                       isSelected: _selectedIndex == 1,
//                       title: 'Profile',
//                       func: () => _onDrawerItemTapped(1),
//                     ),
//                     drawerText(
//                       isSelected: _selectedIndex == 2,
//                       title: 'Contact Us',
//                       func: () => _onDrawerItemTapped(2),
//                     ),
//                     drawerText(
//                       isSelected: _selectedIndex == 3,
//                       title: 'About Us',
//                       func: () => _onDrawerItemTapped(3),
//                     ),
//                     drawerText(
//                       isSelected: _selectedIndex == 4,
//                       title: 'Logout',
//                       func: () => _onDrawerItemTapped(4),
//                     ),
//                     // drawerText(
//                     //   isSelected: _selectedIndex == 5,
//                     //   title: 'FAQ',
//                     //   func: () => _onDrawerItemTapped(5),
//                     // ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//         body: screens[_selectedIndex],
//       ),
//     );
//   }
//
//   Future<bool> _onWillPop() {
//     print('back pressed');
//     setState(() {
//       AppConfig().showSheet(
//         context,
//         const ExitWidget(),
//         bottomSheetHeight: 45.h,
//         isDismissible: true,
//       );
//     });
//     return Future.value(false);
//   }
//
//   drawerText({bool isSelected = false, String? title, func}) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
//       child: GestureDetector(
//         onTap: func,
//         child: Text(
//           title ?? '',
//           style: TextStyle(
//             color: isSelected ? gBlackColor : primaryColor,
//             fontFamily: isSelected ? kFontMedium : kFontBook,
//             fontSize: fontSize18,
//           ),
//         ),
//       ),
//     );
//   }
// }
