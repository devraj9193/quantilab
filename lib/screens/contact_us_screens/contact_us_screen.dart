import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/footer_widget.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFA),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildHero(responsive),
            _buildContactSection(responsive),
            _buildAccreditation(responsive),
            const FooterWidget(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _buildHero(ResponsiveHelper responsive) {
    return SizedBox(
      height: responsive.isMobile ? 28.h : 38.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/contact_us.png',
            fit: BoxFit.cover,
          ),

          // Dark overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.68),
                  ),
                  Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.30),
                  ),
                  Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.60),
                  ),
                ],
              ),
            ),
          ),

          // Hero content
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 35 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.isMobile ? 16 : 22,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withAlpha(
                        AlphaHelper.fromOpacity(0.90),
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'GET IN TOUCH',
                      style: TextStyle(
                        color: gWhiteColor,
                        fontSize: responsive.isMobile
                            ? fontSize10
                            : fontSize11,
                        fontFamily: fontMedium,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),

                  SizedBox(height: 1.5.h),

                  Text(
                    'Contact QuantiLAB',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: gWhiteColor,
                      fontSize: responsive.isMobile
                          ? fontSize24
                          : fontSize30,
                      fontFamily: fontBold,
                    ),
                  ),

                  SizedBox(height: 1.h),

                  Text(
                    'We are here to help and answer your questions.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: gWhiteColor.withAlpha(
                        AlphaHelper.fromOpacity(0.90),
                      ),
                      fontSize: responsive.isMobile
                          ? fontSize11
                          : fontSize13,
                      fontFamily: fontBook,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CONTACT SECTION
  // ============================================================

  Widget _buildContactSection(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: responsive.isMobile ? 5.w : 7.w,
        vertical: responsive.isMobile ? 4.h : 6.h,
      ),
      child: Column(
        children: [
          _buildSectionHeader(
            responsive,
            title: 'Let’s Connect',
            description:
            'Please use the following contact details to get in touch with our team.',
          ),

          SizedBox(height: 4.h),

          LayoutBuilder(
            builder: (context, constraints) {
              if (responsive.isMobile) {
                return Column(
                  children: [
                    _buildContactCard(
                      icon: Icons.location_on_rounded,
                      title: 'Address',
                      description:
                      'Socota Phoenicia, Sayed Hossen Street,\nPhoenix, 73408, Mauritius',
                      index: 0,
                    ),
                    SizedBox(height: 2.h),
                    _buildContactCard(
                      icon: Icons.phone_rounded,
                      title: 'Phone',
                      description:
                      '(230) 427 5802\n(230) 427 5807',
                      index: 1,
                    ),
                    SizedBox(height: 2.h),
                    _buildContactCard(
                      icon: Icons.email_rounded,
                      title: 'Mail Address',
                      description:
                      'info@quantilab.mu\nsales@quantilab.mu',
                      index: 2,
                    ),
                    SizedBox(height: 2.h),
                    _buildContactCard(
                      icon: Icons.access_time_rounded,
                      title: 'Working Hours',
                      description:
                      'Monday to Friday\n09:00am – 05:00pm',
                      index: 3,
                    ),
                  ],
                );
              }

              return GridView.count(
                crossAxisCount: responsive.isTablet ? 2 : 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: responsive.isTablet ? 1.45 : 1.0,
                children: [
                  _buildContactCard(
                    icon: Icons.location_on_rounded,
                    title: 'Address',
                    description:
                    'Socota Phoenicia, Sayed Hossen Street,\nPhoenix, 73408, Mauritius',
                    index: 0,
                  ),
                  _buildContactCard(
                    icon: Icons.phone_rounded,
                    title: 'Phone',
                    description:
                    '(230) 427 5802\n(230) 427 5807',
                    index: 1,
                  ),
                  _buildContactCard(
                    icon: Icons.email_rounded,
                    title: 'Mail Address',
                    description:
                    'info@quantilab.mu\nsales@quantilab.mu',
                    index: 2,
                  ),
                  _buildContactCard(
                    icon: Icons.access_time_rounded,
                    title: 'Working Hours',
                    description:
                    'Monday to Friday\n09:00am – 05:00pm',
                    index: 3,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================

  Widget _buildSectionHeader(
      ResponsiveHelper responsive, {
        required String title,
        required String description,
      }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: gBlackColor,
              fontSize: responsive.isMobile
                  ? fontSize20
                  : fontSize24,
              fontFamily: fontBold,
            ),
          ),

          SizedBox(height: 1.h),

          Container(
            height: 3,
            width: 55,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          SizedBox(height: 1.5.h),

          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 700,
            ),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gHintTextColor,
                fontSize: responsive.isMobile
                    ? fontSize11
                    : fontSize13,
                fontFamily: fontBook,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CONTACT CARD
  // ============================================================

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String description,
    required int index,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 500 + (index * 120),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: _HoverContactCard(
        icon: icon,
        title: title,
        description: description,
      ),
    );
  }

  // ============================================================
  // ACCREDITATION
  // ============================================================

  Widget _buildAccreditation(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: responsive.isMobile ? 5.w : 7.w,
        vertical: 3.h,
      ),
      padding: EdgeInsets.all(
        responsive.isMobile ? 5.w : 35,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor,
            secondaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withAlpha(
              AlphaHelper.fromOpacity(0.18),
            ),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 25 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: gWhiteColor.withAlpha(
                  AlphaHelper.fromOpacity(0.15),
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_rounded,
                color: gWhiteColor,
                size: responsive.isMobile ? 28 : 34,
              ),
            ),

            SizedBox(width: responsive.isMobile ? 4.w : 25),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Accreditation & Memberships',
                    style: TextStyle(
                      color: gWhiteColor,
                      fontSize: responsive.isMobile
                          ? fontSize17
                          : fontSize21,
                      fontFamily: fontBold,
                    ),
                  ),

                  SizedBox(height: 1.5.h),

                  Text(
                    'QuantiLAB is accredited ISO/IEC 17025 '
                        '(full ILAC MRA recognition) by MAURITAS, '
                        'the official accreditation body of Mauritius. '
                        'Access our accreditation schedule, which outlines '
                        'the parameters for which we are accredited.',
                    style: TextStyle(
                      color: gWhiteColor.withAlpha(
                        AlphaHelper.fromOpacity(0.90),
                      ),
                      fontSize: responsive.isMobile
                          ? fontSize11
                          : fontSize13,
                      fontFamily: fontBook,
                      height: 1.6,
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
}


// ============================================================
// HOVER CONTACT CARD
// ============================================================

class _HoverContactCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HoverContactCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  State<_HoverContactCard> createState() => _HoverContactCardState();
}

class _HoverContactCardState extends State<_HoverContactCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHovered
                ? primaryColor.withAlpha(
              AlphaHelper.fromOpacity(0.35),
            )
                : const Color(0xFFE5EEEE),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withAlpha(
                AlphaHelper.fromOpacity(
                  isHovered ? 0.12 : 0.05,
                ),
              ),
              blurRadius: isHovered ? 25 : 15,
              offset: Offset(
                0,
                isHovered ? 10 : 5,
              ),
            ),
          ],
        ),
        transform: Matrix4.translationValues(
          0,
          isHovered ? -6 : 0,
          0,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isHovered
                    ? primaryColor
                    : primaryColor.withAlpha(
                  AlphaHelper.fromOpacity(0.08),
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.icon,
                size: 28,
                color: isHovered
                    ? gWhiteColor
                    : primaryColor,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize15,
                fontFamily: fontBold,
                color: gBlackColor,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize11,
                fontFamily: fontBook,
                color: gHintTextColor,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import '../../utils/constants.dart';
// import '../../widgets/button_widget.dart';
// import '../../widgets/footer_widget.dart';
//
// class ContactUsScreen extends StatelessWidget {
//   const ContactUsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Stack(
//               children: [
//                 Image.asset(
//                   'assets/images/contact_us.png',
//                   fit: BoxFit.cover,
//                   height: 30.h,
//                   width: double.infinity,
//                 ),
//                 Positioned(
//                   right: 7.w,
//                   top: 6.h,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         'Contact',
//                         style: TextStyle(
//                           fontSize: fontSize20,
//                           fontFamily: fontMedium,
//                           color: gWhiteColor,
//                         ),
//                       ),
//                       Text(
//                         'QuantiLAB',
//                         style: TextStyle(
//                           fontSize: fontSize20,
//                           fontFamily: fontMedium,
//                           color: gWhiteColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             Container(
//               padding: EdgeInsets.symmetric(vertical: 2.h,horizontal: 3.w),
//               color: gBlackColor,
//               child: Column(children: [
//                 Text(
//                   'Get in touch',
//                   style: TextStyle(
//                       fontSize: fontSize18,
//                       fontFamily: fontMedium,
//                       color: gWhiteColor),
//                 ),
//                 SizedBox(height: 1.h),
//                 Text(
//                   'Please use the following contact details to get in touch or simply submit your inquiry...',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                       fontSize: fontSize14,
//                       fontFamily: fontMedium,
//                       color: gWhiteColor),
//                 ),
//                 SizedBox(height: 1.h),
//                 contactInfo(Icons.location_on_outlined, 'Address',
//                     'Socota Phoenicia, Sayed Hossen Street, Phoenix, 73408, Mauritius'),
//                 contactInfo(Icons.phone_android_sharp, 'Phone',
//                     '(230) 427 5802 / (230) 427 5807'),
//                 contactInfo(Icons.email_outlined, 'Mail Address',
//                     'info@quantilab.mu\nsales@quantilab.mu'),
//                 contactInfo(Icons.access_time, 'Working Hours',
//                     'Mon to Fri: 09:00am–05:00pm'),
//               ],),
//             ),
//
//             // Stack(
//             //   children: [
//             //     Container(
//             //       color: footerColor,
//             //       height: 135.h,
//             //       child: Column(
//             //         children: [
//             //           Container(
//             //             color: secondaryColor,
//             //             height: 10.h,
//             //           ),
//             //         ],
//             //       ),
//             //     ),
//             //
//             //     Positioned(
//             //       top: 4.h,
//             //       left: 5.w,
//             //       right: 5.w,
//             //       child: Column(
//             //         children: [
//             //           Container(
//             //             color: Colors.white,
//             //             padding: EdgeInsets.symmetric(
//             //                 vertical: 3.h, horizontal: 3.w),
//             //             child: Column(
//             //               crossAxisAlignment: CrossAxisAlignment.start,
//             //               children: [
//             //                 buildTextField('Name', 'Name'),
//             //                 buildTextField('Phone', 'Phone'),
//             //                 buildTextField('Email', 'Email'),
//             //                 buildTextField('Subject', 'Subject'),
//             //                 buildTextField('Message', 'Message', maxLines: 5),
//             //                 ButtonWidget(
//             //                   text: "Submit Enquiry",
//             //                   onPressed: () {},
//             //                   isLoading: false,
//             //                   color: primaryColor,
//             //                   buttonWidth: double.maxFinite,
//             //                   radius: 0,
//             //                 ),
//             //               ],
//             //             ),
//             //           ),
//             //           SizedBox(height: 3.h),
//             //           Text(
//             //             'Get in touch',
//             //             style: TextStyle(
//             //                 fontSize: fontSize18,
//             //                 fontFamily: fontMedium,
//             //                 color: gWhiteColor),
//             //           ),
//             //           SizedBox(height: 1.h),
//             //           Text(
//             //             'Please use the following contact details to get in touch or simply submit your inquiry...',
//             //             textAlign: TextAlign.center,
//             //             style: TextStyle(
//             //                 fontSize: fontSize14,
//             //                 fontFamily: fontMedium,
//             //                 color: gWhiteColor),
//             //           ),
//             //           SizedBox(height: 1.h),
//             //           contactInfo(Icons.location_on_outlined, 'Address',
//             //               'Socota Phoenicia, Sayed Hossen Street, Phoenix, 73408, Mauritius'),
//             //           contactInfo(Icons.phone_android_sharp, 'Phone',
//             //               '(230) 427 5802 / (230) 427 5807'),
//             //           contactInfo(Icons.email_outlined, 'Mail Address',
//             //               'info@quantilab.mu\nsales@quantilab.mu'),
//             //           contactInfo(Icons.access_time, 'Working Hours',
//             //               'Mon to Fri: 09:00am–05:00pm'),
//             //         ],
//             //       ),
//             //     ),
//             //   ],
//             // ),
//             Container(
//               color: gWhiteColor,
//               padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 5.w),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Accreditation & Memberships',
//                     style: TextStyle(
//                       fontSize: fontSize14,
//                       fontFamily: fontMedium,
//                       color: secondaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     'QuantiLAB is accredited ISO/IEC 17025 (full ILAC MRA recognition) by MAURITAS, the official accreditation body of MAURITIUS. Access our accreditation schedule, which outlines the parameters for which we are accredited.',
//                     style: TextStyle(
//                       fontSize: fontSize12,
//                       fontFamily: fontMedium,
//                       color: gBlackColor,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             FooterWidget(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   buildTextField(String title, String hint, {int maxLines = 1}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.only(bottom: 1.h),
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: fontSize12,
//               fontFamily: fontMedium,
//               color: gBlackColor,
//             ),
//           ),
//         ),
//         Container(
//           margin: EdgeInsets.only(bottom: 2.h),
//           child: TextField(
//             maxLines: maxLines,
//             decoration: InputDecoration(
//               hintText: hint,
//               filled: true,
//               hintStyle: TextStyle(
//                 fontSize: fontSize12,
//                 fontFamily: fontBook,
//                 color: gGreyColor.withOpacity(0.7),
//               ),
//               fillColor: Color(0xFFF0F9F9), // Light grey background
//               contentPadding:
//                   EdgeInsets.symmetric(horizontal: 12, vertical: 15),
//               border: OutlineInputBorder(
//                 borderSide: BorderSide.none,
//                 borderRadius: BorderRadius.zero,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderSide: BorderSide.none,
//                 borderRadius: BorderRadius.zero,
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderSide: BorderSide.none,
//                 borderRadius: BorderRadius.zero,
//               ),
//             ),
//             style: TextStyle(
//               fontSize: fontSize13,
//               fontFamily: fontMedium,
//               color: gBlackColor,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget contactInfo(IconData icon, String title, String description) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 1.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Icon(
//             icon,
//             color: secondaryColor,
//             size: 3.h,
//           ),
//           Padding(
//             padding: EdgeInsets.symmetric(vertical: 0.5.h),
//             child: Text(
//               title,
//               style: TextStyle(
//                 fontSize: fontSize14,
//                 fontFamily: fontMedium,
//                 color: primaryColor,
//               ),
//             ),
//           ),
//           Text(
//             description,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: fontSize12,
//               fontFamily: fontMedium,
//               color: gWhiteColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
