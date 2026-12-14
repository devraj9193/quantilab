import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/footer_widget.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({super.key});

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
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
            _buildStats(responsive),
            _buildWhoWeAre(responsive),
            _buildShareholding(responsive),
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
      width: double.infinity,
      height: responsive.isMobile ? 30.h : 40.h,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            "assets/images/example1.png",
            fit: BoxFit.cover,
          ),

          // Dark gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.70),
                  ),
                  Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.30),
                  ),
                  Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.55),
                  ),
                ],
              ),
            ),
          ),

          // Decorative circle
          Positioned(
            right: -60,
            bottom: -80,
            child: Container(
              width: responsive.isMobile ? 180 : 280,
              height: responsive.isMobile ? 180 : 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: gWhiteColor.withAlpha(
                    AlphaHelper.fromOpacity(0.15),
                  ),
                  width: 2,
                ),
              ),
            ),
          ),

          // Hero content
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                left: responsive.isMobile ? 7.w : 10.w,
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        35 * (1 - value),
                      ),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        'ABOUT QUANTILAB',
                        style: TextStyle(
                          color: gWhiteColor,
                          fontSize: responsive.isMobile
                              ? fontSize09
                              : fontSize10,
                          fontFamily: fontMedium,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),

                    SizedBox(height: 1.5.h),

                    Text(
                      'Our Corporate\nProfile',
                      style: TextStyle(
                        fontSize: responsive.isMobile
                            ? fontSize24
                            : 30.dp,
                        fontFamily: fontBold,
                        color: gWhiteColor,
                        height: 1.15,
                      ),
                    ),

                    SizedBox(height: 1.h),

                    Container(
                      height: 3,
                      width: 60,
                      decoration: BoxDecoration(
                        color: secondaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATS
  // ============================================================

  Widget _buildStats(ResponsiveHelper responsive) {
    return Transform.translate(
      offset: const Offset(0, -25),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 5.w : 8.w,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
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
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              vertical: responsive.isMobile ? 2.5.h : 3.h,
              horizontal: responsive.isMobile ? 3.w : 2.w,
            ),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(
                    AlphaHelper.fromOpacity(0.08),
                  ),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (responsive.isMobile) {
                  return Column(
                    children: [
                      _statItem(
                        value: "30+",
                        label: "Years Experience",
                        icon: Icons.workspace_premium_rounded,
                        index: 0,
                      ),
                      _statDivider(),
                      _statItem(
                        value: "1,100+",
                        label: "Clients",
                        icon: Icons.people_alt_rounded,
                        index: 1,
                      ),
                      _statDivider(),
                      _statItem(
                        value: "70+",
                        label: "Employees",
                        icon: Icons.groups_rounded,
                        index: 2,
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: _statItem(
                        value: "30+",
                        label: "Years Experience",
                        icon: Icons.workspace_premium_rounded,
                        index: 0,
                      ),
                    ),
                    _verticalDivider(),
                    Expanded(
                      child: _statItem(
                        value: "1,100+",
                        label: "Clients",
                        icon: Icons.people_alt_rounded,
                        index: 1,
                      ),
                    ),
                    _verticalDivider(),
                    Expanded(
                      child: _statItem(
                        value: "70+",
                        label: "Employees",
                        icon: Icons.groups_rounded,
                        index: 2,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _statItem({
    required String value,
    required String label,
    required IconData icon,
    required int index,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 500 + (index * 150),
      ),
      curve: Curves.easeOutBack,
      builder: (context, animation, child) {
        return Transform.scale(
          scale: 0.90 + (animation * 0.10),
          child: child,
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: primaryColor.withAlpha(
                AlphaHelper.fromOpacity(0.08),
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 22,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              fontSize: fontSize23,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize11,
              fontFamily: fontBook,
              color: secondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 75,
      width: 1,
      color: borderColor,
    );
  }

  Widget _statDivider() {
    return Container(
      height: 1,
      width: 80.w,
      margin: EdgeInsets.symmetric(vertical: 2.h),
      color: borderColor,
    );
  }

  // ============================================================
  // WHO WE ARE
  // ============================================================

  Widget _buildWhoWeAre(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.isMobile ? 5.w : 8.w,
        vertical: 2.h,
      ),
      child: _animatedSection(
        index: 0,
        child: _contentCard(
          icon: Icons.business_rounded,
          title: "Who We Are",
          child: Text(
            "QuantiLAB was incorporated on the 2nd December 2013. "
                "Since then, the company has grown with 43 employees, "
                "offering expertise across 7 segments...",
            style: TextStyle(
              fontSize: responsive.isMobile
                  ? fontSize11
                  : fontSize13,
              fontFamily: fontBook,
              color: gHintTextColor,
              height: 1.7,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SHAREHOLDING
  // ============================================================

  Widget _buildShareholding(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.isMobile ? 5.w : 8.w,
        vertical: 1.h,
      ),
      child: _animatedSection(
        index: 1,
        child: _contentCard(
          icon: Icons.account_tree_rounded,
          title: "Shareholding Structure",
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.isMobile ? 8.w : 60,
                vertical: 2.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF6FAFA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: borderColor,
                ),
              ),
              child: Image.asset(
                "assets/images/logo1.png",
                height: responsive.isMobile ? 5.h : 7.h,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ACCREDITATION
  // ============================================================

  Widget _buildAccreditation(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.isMobile ? 5.w : 8.w,
        vertical: 2.h,
      ),
      child: _animatedSection(
        index: 2,
        child: Container(
          width: double.infinity,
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: gWhiteColor.withAlpha(
                    AlphaHelper.fromOpacity(0.15),
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.verified_rounded,
                  color: gWhiteColor,
                  size: responsive.isMobile ? 26 : 32,
                ),
              ),

              SizedBox(
                width: responsive.isMobile ? 4.w : 25,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Accreditation & Memberships",
                      style: TextStyle(
                        fontSize: responsive.isMobile
                            ? fontSize17
                            : fontSize21,
                        fontFamily: fontBold,
                        color: gWhiteColor,
                      ),
                    ),

                    SizedBox(height: 1.5.h),

                    Text(
                      "QuantiLAB is accredited ISO/IEC 17025 by "
                          "MAURITAS. Access our accreditation schedule...",
                      style: TextStyle(
                        fontSize: responsive.isMobile
                            ? fontSize11
                            : fontSize13,
                        fontFamily: fontBook,
                        color: gWhiteColor.withAlpha(
                          AlphaHelper.fromOpacity(0.90),
                        ),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CONTENT CARD
  // ============================================================

  Widget _contentCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        ResponsiveHelper(context).isMobile ? 5.w : 30,
      ),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(
              AlphaHelper.fromOpacity(0.04),
            ),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: primaryColor.withAlpha(
                    AlphaHelper.fromOpacity(0.08),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: primaryColor,
                  size: 23,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: fontSize17,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          Container(
            height: 2,
            width: 45,
            color: secondaryColor,
          ),

          SizedBox(height: 1.5.h),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // SECTION ANIMATION
  // ============================================================

  Widget _animatedSection({
    required int index,
    required Widget child,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 600 + (index * 150),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              25 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
//
// import '../../utils/constants.dart';
// import '../../widgets/footer_widget.dart';
//
// class AboutUsScreen extends StatelessWidget {
//   const AboutUsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           Stack(
//             alignment: Alignment.centerLeft,
//             children: [
//               Image.asset(
//                 "assets/images/example1.png",
//                 fit: BoxFit.fill,
//                 height: 35.h,
//                 width: double.infinity,
//               ),
//               Padding(
//                 padding: EdgeInsets.only(left: 10.w),
//                 child: Text(
//                   "Our Corporate\nProfile",
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 30.dp,
//                     fontFamily: fontMedium,
//                     color: gWhiteColor,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           Container(
//             margin:
//                 EdgeInsets.only(top: 2.h, left: 6.w, right: 6.w, bottom: 2.h),
//             padding: EdgeInsets.only(top: 2.h),
//             decoration: BoxDecoration(
//               color: gWhiteColor,
//               boxShadow: [
//                 BoxShadow(color: gGreyColor.withOpacity(0.5), blurRadius: 6),
//               ],
//             ),
//             child: Column(
//               children: [
//                 infoCard("30+", "Years Experience"),
//                 infoCard("1,100+", "Clients"),
//                 infoCard("70+", "Employees"),
//                 Container(
//                   height: 0.5.h,
//                   width: double.maxFinite,
//                   color: secondaryColor,
//                 )
//               ],
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 3.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 sectionTitle("Who we are"),
//                 const Text(
//                   "QuantiLAB was incorporated on the 2nd December 2013. Since then, the company has grown with 43 employees, offering expertise across 7 segments...",
//                   style: TextStyle(fontSize: 14),
//                 ),
//                 sectionTitle("Shareholding Structure"),
//                 Image.asset(
//                   "assets/images/logo1.png",
//                   height: 5.h,
//                 ),
//                 sectionTitle("Accreditation & Memberships"),
//                 Text(
//                   "QuantiLAB is accredited ISO/IEC 17025 by MAURITAS. Access our accreditation schedule...",
//                   style: TextStyle(fontSize: 14),
//                 ),
//                 SizedBox(height: 3.h),
//               ],
//             ),
//           ),
//           FooterWidget(),
//         ],
//       ),
//     );
//   }
//
//   infoCard(String value, String label) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           value,
//           style: TextStyle(
//               fontSize: 25.dp, fontFamily: kFontMedium, color: gBlackColor),
//         ),
//         Text(
//           label,
//           style: TextStyle(
//               fontSize: fontSize16,
//               fontFamily: kFontBook,
//               color: secondaryColor),
//         ),
//         SizedBox(height: 2.5.h),
//       ],
//     );
//   }
//
//   Widget sectionTitle(String title) {
//     return Padding(
//       padding:  EdgeInsets.symmetric(vertical: 1.h),
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: fontSize15,
//           fontFamily: kFontMedium,
//           color: secondaryColor,
//         ),
//       ),
//     );
//   }
// }
