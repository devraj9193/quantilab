import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:quantilab_web/widgets/common_divider.dart';

import '../../controllers/models/auth_models/login_model.dart';
import '../../controllers/models/categories_model/get_appointments_model.dart';
import '../../dashboard_screen.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'categories_screens/categories_screen.dart';
import 'widgets/categories_common_widget.dart';

class AppointmentDetails extends StatefulWidget {
  final Ongoing appointment;
  final UserDetails? userDetails;
  final bool isUpcoming;
  final int tapIndex;

  const AppointmentDetails({
    super.key,
    required this.appointment,
    this.userDetails,
    this.isUpcoming = false,
    required this.tapIndex,
  });

  @override
  State<AppointmentDetails> createState() => _AppointmentDetailsState();
}

class _AppointmentDetailsState extends State<AppointmentDetails>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Animation<double> _fadeAnimation(int index) {
    final start = index * 0.12;

    return CurvedAnimation(
      parent: _animationController,
      curve: Interval(start, 1.0, curve: Curves.easeOut),
    );
  }

  Animation<Offset> _slideAnimation(int index) {
    final start = index * 0.12;

    return Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(start, 1.0, curve: Curves.easeOutCubic),
      ),
    );
  }

  Widget _animatedSection({required int index, required Widget child}) {
    return FadeTransition(
      opacity: _fadeAnimation(index),
      child: SlideTransition(position: _slideAnimation(index), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        body: SafeArea(
          child: Column(
            children: [
              CommonAppBar(
                title: widget.appointment.client?.name ?? '',
                subtitle: 'Appointment Details',
                onBack: () {
                  NavigationHelper.push(
                    context,
                    DashboardScreen(
                      initialIndex: 0,
                      tapIndex: widget.tapIndex,
                    ),
                  );
                },
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: responsive.isMobile ? double.infinity : 1200,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(
                              horizontal: responsive.isMobile ? 12 : 24,
                            ),
                            child: Column(
                              children: [
                                SizedBox(height: responsive.isMobile ? 12 : 20),
                                _animatedSection(
                                  index: 0,
                                  child: _buildHeader(),
                                ),
                                SizedBox(height: responsive.isMobile ? 12 : 20),
                                _animatedSection(
                                  index: 1,
                                  child: _buildSchedule(),
                                ),
                                SizedBox(height: responsive.isMobile ? 12 : 20),
                                _animatedSection(
                                  index: 2,
                                  child: _buildInformation(),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                        _animatedSection(
                          index: 3,
                          child: _buildChecklistButton(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // HEADER
  // ===========================================================================

  Widget _buildHeader() {
    final client = widget.appointment.client;
    final responsive = ResponsiveHelper(context);
    final isMobile = responsive.isMobile;

    final bannerHeight = isMobile ? 180.0 : 260.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(
              AlphaHelper.fromOpacity(0.07),
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        child: Column(
          children: [
            SizedBox(
              height: bannerHeight,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ThumbnailView(
                      context: context,
                      imageUrl: client?.banner,
                      width: double.infinity,
                      height: bannerHeight,
                      fit: BoxFit.fill,
                      borderRadius: 0,
                      enablePreview: false,
                      lazyLoad: false,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            gBlackColor.withAlpha(
                              AlphaHelper.fromOpacity(0.75),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _buildTypeChip(),
                  ),
                  Positioned(
                    left: isMobile ? 14 : 22,
                    right: isMobile ? 14 : 22,
                    bottom: isMobile ? 14 : 20,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildLogo(),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                client?.name ?? 'Client',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: gWhiteColor,
                                  fontSize: isMobile ? 16 : fontSize20,
                                  fontFamily: kFontBold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              buildRoleBasedText(
                                roleId: widget.userDetails?.roleId,
                                text: widget.appointment.auditorName,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 22,
                vertical: isMobile ? 12 : 14,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: primaryColor.withAlpha(
                        AlphaHelper.fromOpacity(0.10),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.assignment_outlined,
                      size: 19,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.appointment.checklist ?? '-',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isMobile ? 12 : fontSize12,
                        fontFamily: kFontMedium,
                        color: gBlackColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // LOGO
  // ===========================================================================

  Widget _buildLogo() {
    final logo = widget.appointment.client?.logo;

    return Container(
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(
              AlphaHelper.fromOpacity(0.15),
            ),
            blurRadius: 10,
          ),
        ],
      ),
      child: logo != null && logo.isNotEmpty
          ? ThumbnailView(
              context: context,
              imageUrl: logo,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              borderRadius: 10,
              enablePreview: false,
              lazyLoad: false,
            )
          : Icon(
              Icons.business_rounded,
              color: primaryColor,
              size: 30,
            ),
    );
  }

  // ===========================================================================
  // APPOINTMENT TYPE
  // ===========================================================================

  Widget _buildTypeChip() {
    final type = widget.appointment.aptType ?? '';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 1.w,
        vertical: 0.6.h,
      ),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(
              AlphaHelper.fromOpacity(0.10),
            ),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          appointmentIcon(type),
          if (type.isNotEmpty) ...[
            SizedBox(width: 0.5.w),
            Text(
              type,
              style: TextStyle(
                fontSize: fontSize10,
                fontFamily: kFontMedium,
                color: gBlackColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // DATE + DURATION
  // ===========================================================================

  Widget _buildSchedule() {
    final responsive = ResponsiveHelper(context);
    final isMobile = responsive.isMobile;

    if (isMobile) {
      return Column(
        children: [
          _buildScheduleCard(
            icon: Icons.calendar_month_rounded,
            title: 'Date',
            value: formattedDate(
              widget.appointment.date ?? '',
            ),
          ),
          const SizedBox(height: 10),
          _buildScheduleCard(
            icon: Icons.access_time_rounded,
            title: 'Duration',
            value: widget.appointment.auditDuration ?? '-',
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildScheduleCard(
            icon: Icons.calendar_month_rounded,
            title: 'Date',
            value: formattedDate(
              widget.appointment.date ?? '',
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildScheduleCard(
            icon: Icons.access_time_rounded,
            title: 'Duration',
            value: widget.appointment.auditDuration ?? '-',
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    final responsive = ResponsiveHelper(context);
    final isMobile = responsive.isMobile;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gGreyColor.withAlpha(
            AlphaHelper.fromOpacity(0.12),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: gGreyColor.withAlpha(
              AlphaHelper.fromOpacity(0.06),
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: primaryColor.withAlpha(
                AlphaHelper.fromOpacity(0.10),
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : fontSize09,
                    fontFamily: kFontBook,
                    color: gHintTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isMobile ? 12 : fontSize11,
                    fontFamily: kFontMedium,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // INFORMATION
  // ===========================================================================

  Widget _buildInformation() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(1.5.w),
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
            color: gGreyColor.withAlpha(
              AlphaHelper.fromOpacity(0.06),
            ),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Appointment Information',
            style: TextStyle(
              fontSize: fontSize15,
              fontFamily: kFontBold,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 1.h),
          _buildInfoRow(
            Icons.business_outlined,
            'Client',
            widget.appointment.client?.name ?? '-',
          ),
          CommonDivider(),
          _buildInfoRow(
            Icons.assignment_outlined,
            'Checklist',
            widget.appointment.checklist ?? '-',
          ),
          CommonDivider(),
          _buildInfoRow(
            Icons.person_outline_rounded,
            'Auditor',
            widget.appointment.auditorName ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String title,
    String value,
  ) {
    final responsive = ResponsiveHelper(context);
    final isMobile = responsive.isMobile;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 9 : 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: primaryColor,
          ),
          const SizedBox(width: 10),
          Text(
            '$title:',
            style: TextStyle(
              fontSize: isMobile ? 11 : fontSize11,
              fontFamily: kFontBook,
              color: gHintTextColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isMobile ? 12 : fontSize12,
                fontFamily: kFontMedium,
                color: gBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // VIEW CHECKLIST
  // ===========================================================================

  Widget _buildChecklistButton() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: ButtonWidget(
        text: 'View Checklist',
        onPressed: () {
          NavigationHelper.push(
            context,
            CategoriesScreen(
                appointment: widget.appointment,
                tapIndex: widget.tapIndex,
                userDetails: widget.userDetails,
                isUpcoming: widget.isUpcoming),
          );
        },
        isLoading: false,
        radius: 12,
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:quantilab_web/utils/navigation_helper.dart';
//
// import '../../controllers/models/auth_models/login_model.dart';
// import '../../controllers/models/categories_model/get_appointments_model.dart';
// import '../../dashboard_screen.dart';
// import '../../utils/constants.dart';
// import '../../utils/opacity_to_alpha.dart';
// import '../../utils/responsive_helper.dart';
// import '../../widgets/button_widget.dart';
// import '../../widgets/common_app_bar_widget.dart';
// import 'categories_screens/categories_screen.dart';
// import 'widgets/about_us_widget.dart';
// import 'widgets/categories_common_widget.dart';
// import 'widgets/image_widget.dart';
//
// class AppointmentDetails extends StatefulWidget {
//   final Ongoing appointment;
//   final UserDetails? userDetails;
//   final bool isUpcoming;
//   final int tapIndex;
//
//   const AppointmentDetails({
//     super.key,
//     required this.appointment,
//     this.userDetails,
//     this.isUpcoming = false,
//     required this.tapIndex,
//   });
//
//   @override
//   State<AppointmentDetails> createState() => _AppointmentDetailsState();
// }
//
// class _AppointmentDetailsState extends State<AppointmentDetails> {
//   final paddingH = EdgeInsets.symmetric(horizontal: 5.w);
//   final titleStyle = TextStyle(
//       color: gBlackColor, fontSize: fontSize15, fontFamily: kFontMedium);
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         appBar: CommonAppBarWidget(
//           showTitleText: true,
//           title: "Appointment Details",
//           onBackTap: () => NavigationHelper.push(context,
//               DashboardScreen(initialIndex: 0, tapIndex: widget.tapIndex)),
//         ),
//         body: SafeArea(
//           child: Padding(
//             padding: EdgeInsets.symmetric(
//                 horizontal: responsive.isMobile ? 0 : 28.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: 1.h),
//                 // Padding(
//                 //   padding: EdgeInsets.only(left: 5.w, top: 2.h),
//                 //   child: Text(
//                 //     "Appointment Details",
//                 //     style: TextStyle(
//                 //       color: gBlackColor,
//                 //       fontSize: fontSize20,
//                 //       fontFamily: kFontMedium,
//                 //     ),
//                 //   ),
//                 // ),
//                 Expanded(
//                   child: SingleChildScrollView(
//                     child: Column(
//                       children: [
//                         Padding(
//                           padding: paddingH,
//                           child: Column(
//                             children: [
//                               SizedBox(height: 1.h),
//                               CommonNetworkImage(
//                                 url: widget.appointment.client?.banner ?? '',
//                                 fit: BoxFit.fill,
//                               ),
//                               SizedBox(height: 1.h),
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(widget.appointment.client?.name ?? '',
//                                       style: titleStyle),
//                                   SizedBox(width: 2.w),
//                                   appointmentIcon(
//                                       widget.appointment.aptType ?? ''),
//                                 ],
//                               ),
//                               buildRoleBasedText(
//                                   roleId: widget.userDetails?.roleId,
//                                   text: widget.appointment.auditorName),
//                             ],
//                           ),
//                         ),
//                         buildDateTimeBar(),
//                         buildActionButtons(),
//                         buildAboutSection(),
//                       ],
//                     ),
//                   ),
//                 ),
//                 buildChecklistButton(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget buildDateTimeBar() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
//       margin: EdgeInsets.symmetric(vertical: 2.h),
//       color: appointmentTabColor,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           buildIconText(Icons.calendar_today,
//               formattedDate(widget.appointment.date ?? '')),
//           buildIconText(
//               Icons.access_time, widget.appointment.auditDuration ?? ''),
//         ],
//       ),
//     );
//   }
//
//   Widget buildIconText(IconData icon, String text) {
//     return Row(
//       children: [
//         Icon(icon, size: 3.h, color: primaryColor),
//         SizedBox(width: 1.w),
//         Text(
//           text,
//           style: TextStyle(
//             color: gBlackColor,
//             fontSize: fontSize15,
//             fontFamily: kFontBook,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget buildActionButtons() {
//     return Padding(
//       padding: paddingH,
//       child: Row(
//         children: [
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: () => launchPhoneCall(
//                   widget.appointment.client?.contactNumber ?? ''),
//               icon: Icon(Icons.call, color: gWhiteColor),
//               label: Text(
//                 'Call',
//                 style: TextStyle(
//                   color: gWhiteColor,
//                   fontSize: fontSize13,
//                   fontFamily: kFontMedium,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 padding: EdgeInsets.symmetric(vertical: 1.h),
//                 backgroundColor: primaryColor,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8)),
//               ),
//             ),
//           ),
//           SizedBox(width: 2.w),
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: () =>
//                   launchEmail(context, widget.appointment.client?.email ?? ''),
//               icon: Icon(Icons.email_outlined, color: gWhiteColor),
//               label: Text(
//                 'Email',
//                 style: TextStyle(
//                   color: gWhiteColor,
//                   fontSize: fontSize13,
//                   fontFamily: kFontMedium,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 padding: EdgeInsets.symmetric(vertical: 1.h),
//                 backgroundColor:
//                     secondaryColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8)),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget buildAboutSection() {
//     final client = widget.appointment.client;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('About Us:', style: titleStyle),
//           AboutUsWidget(
//               title: 'Contact Person', answer: client?.contactPerson ?? ''),
//           Row(
//             children: [
//               Expanded(
//                   child: AboutUsWidget(
//                       title: 'Address', answer: client?.address ?? '')),
//               GestureDetector(
//                 onTap: () => launchMap(context, client?.address ?? ''),
//                 child: Icon(Icons.location_on_outlined,
//                     color: secondaryColor, size: 3.h),
//               ),
//             ],
//           ),
//           AboutUsWidget(title: 'Client Code', answer: client?.clientCode ?? ''),
//           AboutUsWidget(
//               title: 'Registration Number',
//               answer: client?.registrationNumber ?? ''),
//         ],
//       ),
//     );
//   }
//
//   Widget buildChecklistButton() {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 2.h, left: 5.w, right: 5.w),
//       child: ButtonWidget(
//         text: "View Checklist",
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => CategoriesScreen(
//                 appointment: widget.appointment,
//                 tapIndex: widget.tapIndex,
//                 userDetails: widget.userDetails,
//                 isUpcoming: widget.isUpcoming,
//               ),
//             ),
//           );
//         },
//         isLoading: false,
//         radius: 8,
//       ),
//     );
//   }
// }
