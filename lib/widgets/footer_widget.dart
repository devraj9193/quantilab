import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../utils/constants.dart';
import '../utils/opacity_to_alpha.dart';
import '../utils/responsive_helper.dart';

class FooterWidget extends StatelessWidget {
  const FooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      width: double.infinity,
      color: footerColor,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.isMobile ? 6.w : 7.w,
              vertical: 5.h,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (responsive.isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _aboutSection(),
                      _usefulLinksSection(),
                      _servicesSection(),
                      _contactSection(),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _aboutSection(),
                    ),
                    const SizedBox(width: 35),
                    Expanded(
                      child: _usefulLinksSection(),
                    ),
                    const SizedBox(width: 35),
                    Expanded(
                      child: _servicesSection(),
                    ),
                    const SizedBox(width: 35),
                    Expanded(
                      child: _contactSection(),
                    ),
                  ],
                );
              },
            ),
          ),

          _socialSection(),

          Container(
            width: double.infinity,
            color: secondaryColor,
            padding: EdgeInsets.symmetric(
              horizontal: 5.w,
              vertical: 2.h,
            ),
            child: Column(
              children: [
                Image.asset(
                  "assets/images/logo1.png",
                  height: 4.h,
                  color: gWhiteColor,
                ),

                SizedBox(height: 1.5.h),

                Text(
                  "Copyright © 2024 QuantiLAB. All rights reserved.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: gWhiteColor,
                    fontSize: fontSize11,
                    fontFamily: kFontBook,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ABOUT
  // ============================================================

  Widget _aboutSection() {
    return _footerColumn(
      title: "About QuantiLAB",
      child: Text(
        "QuantiLAB is a modern, state-of-the-art lab offering "
            "analytical solutions in a highly regulated industry.",
        style: TextStyle(
          fontSize: fontSize12,
          fontFamily: fontBook,
          color: gWhiteColor.withAlpha(
            AlphaHelper.fromOpacity(0.75),
          ),
          height: 1.6,
        ),
      ),
    );
  }

  // ============================================================
  // USEFUL LINKS
  // ============================================================

  Widget _usefulLinksSection() {
    return _footerColumn(
      title: "Useful Links",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _footerLink("Our Leadership Team"),
          _footerLink("Quality System"),
          _footerLink("Contact Us"),
          _footerLink("Privacy Policy"),
          _footerLink("Terms & Conditions"),
        ],
      ),
    );
  }

  // ============================================================
  // SERVICES
  // ============================================================

  Widget _servicesSection() {
    return _footerColumn(
      title: "Our Services",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _footerLink("Environmental"),
          _footerLink("Pharmaceutical"),
          _footerLink("Petroleum"),
          _footerLink("Inspection Services"),
          _footerLink("Audit, Training & Certification"),
        ],
      ),
    );
  }

  // ============================================================
  // CONTACT
  // ============================================================

  Widget _contactSection() {
    return _footerColumn(
      title: "Get In Touch",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _contactItem(
            Icons.location_on_rounded,
            "Socota Phoenicia, Sayed Hossen Street,\n"
                "Phoenix, 73408, Mauritius",
          ),
          _contactItem(
            Icons.phone_rounded,
            "(230) 427 5807",
          ),
          _contactItem(
            Icons.email_rounded,
            "info@quantilab.mu",
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER COLUMN
  // ============================================================

  Widget _footerColumn({
    required String title,
    required Widget child,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: 3.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: fontSize16,
              fontFamily: fontBold,
              color: primaryColor,
            ),
          ),

          SizedBox(height: 1.5.h),

          Container(
            height: 2,
            width: 40,
            color: secondaryColor,
          ),

          SizedBox(height: 1.5.h),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER LINK
  // ============================================================

  Widget _footerLink(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: InkWell(
          onTap: () {},
          child: Row(
            children: [
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 10,
                color: secondaryColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBook,
                    color: gWhiteColor.withAlpha(
                      AlphaHelper.fromOpacity(0.78),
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

  // ============================================================
  // CONTACT ITEM
  // ============================================================

  Widget _contactItem(
      IconData icon,
      String text,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: primaryColor.withAlpha(
                AlphaHelper.fromOpacity(0.12),
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 15,
              color: secondaryColor,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontBook,
                color: gWhiteColor.withAlpha(
                  AlphaHelper.fromOpacity(0.78),
                ),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SOCIAL
  // ============================================================

  Widget _socialSection() {
    return Padding(
      padding: EdgeInsets.only(
        left: 7.w,
        right: 7.w,
        bottom: 3.h,
      ),
      child: Row(
        children: [
          _socialButton(
            "assets/images/facebook.png",
          ),
          const SizedBox(width: 12),
          _socialButton(
            "assets/images/linkedIn.png",
          ),
        ],
      ),
    );
  }

  Widget _socialButton(String image) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Image.asset(
          image,
          height: 18,
          width: 18,
          color: gWhiteColor,
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
//
// import '../utils/constants.dart';
//
// class FooterWidget extends StatelessWidget {
//   const FooterWidget({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: footerColor,
//       child: Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.only(top: 3.h, left: 3.w, right: 3.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 sectionTitle("About QuantiLAB"),
//                 footerText(
//                   title:
//                       "QuantiLAB is a modern, state-of-the-art lab offering analytical solutions in a highly regulated industry...",
//                 ),
//                 sectionTitle("Useful Links"),
//                 footerText(
//                   title: 'Our Leadership Team',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Quality System',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Contact Us',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Privacy Policy',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Terms & Conditions',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 sectionTitle("Our Services"),
//                 footerText(
//                   title: 'Environmental',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Pharmaceutical',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Petroleum',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Inspection Services',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'Audit, Training & Certification',
//                   isDot: true,
//                   func: () {},
//                 ),
//                 sectionTitle("Get In Touch"),
//                 footerText(
//                   title:
//                       'Socota Phoenicia, Sayed Hossen street, Phoenix, 73408, Mauritius',
//                   isIcon: true,
//                   icon: Icons.location_on,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: '(230) 427 5807',
//                   isIcon: true,
//                   icon: Icons.phone,
//                   func: () {},
//                 ),
//                 footerText(
//                   title: 'info@quantilab.mu',
//                   isIcon: true,
//                   icon: Icons.email_outlined,
//                   func: () {},
//                 ),
//               ],
//             ),
//           ),
//           socialMediaLinks(),
//           Container(
//             color: secondaryColor,
//             width: double.infinity,
//             margin: EdgeInsets.only(top: 3.h),
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Image(
//                   image: const AssetImage("assets/images/logo1.png"),
//                   height: 4.h,
//                   color: gWhiteColor,
//                 ),
//                 SizedBox(height: 2.h),
//                 Center(
//                   child: Text(
//                     "Copyright © 2024 QuantiLAB. All rights reserved.",
//                     style: TextStyle(
//                       color: gWhiteColor,
//                       fontSize: fontSize13,
//                       fontFamily: kFontBook,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }
//
//   sectionTitle(String title) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 1.5.h),
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: fontSize18,
//           fontFamily: fontMedium,
//           color: primaryColor,
//         ),
//       ),
//     );
//   }
//
//   footerText(
//       {String? title,
//       bool isDot = false,
//       Function()? func,
//       bool isIcon = false,
//       IconData? icon}) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 1.h),
//       child: GestureDetector(
//         onTap: func,
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             if (isDot)
//               Container(
//                 height: 1.h,
//                 width: 2.w,
//                 margin: EdgeInsets.only(right: 1.w),
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: primaryColor,
//                 ),
//               ),
//             isIcon
//                 ? Padding(
//                     padding: EdgeInsets.only(right: 2.w),
//                     child: Icon(
//                       icon,
//                       color: secondaryColor,
//                       size: 3.h,
//                     ),
//                   )
//                 : const SizedBox(),
//             Expanded(
//               child: Text(
//                 title ?? '',
//                 style: TextStyle(
//                   fontSize: fontSize14,
//                   fontFamily: fontBook,
//                   color: gWhiteColor,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   socialMediaLinks() {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () {},
//             child: Container(
//               padding: EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: secondaryColor,
//               ),
//               child: Image(
//                 image: AssetImage("assets/images/facebook.png"),
//                 height: 2.h,
//                 color: gWhiteColor,
//               ),
//             ),
//           ),
//           SizedBox(width: 3.w),
//           GestureDetector(
//             onTap: () {},
//             child: Container(
//               padding: EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: secondaryColor,
//               ),
//               child: Container(
//                 color: gWhiteColor,
//                 child: Image(
//                   image: AssetImage("assets/images/linkedIn.png"),
//                   height: 2.h,
//                   color: secondaryColor,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
