import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../utils/constants.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/footer_widget.dart';
import 'testimonial_widget.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showFab = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 60 && !_showFab) {
        setState(() => _showFab = true);
      } else if (_scrollController.offset <= 60 && _showFab) {
        setState(() => _showFab = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Image.asset(
                "assets/images/example1.png",
                fit: BoxFit.fill,
                width: double.infinity,
                height: 35.h,
              ),
              Positioned(
                left: 3.w,
                top: 10.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Welcome to QuantiLAB,\na ',
                            style: TextStyle(
                              fontFamily: fontMedium,
                              color: gBlackColor,
                              fontSize: fontSize20,
                            ),
                          ),
                          TextSpan(
                            text: "QIMA",
                            style: TextStyle(
                              fontFamily: fontBook,
                              color: secondaryColor,
                              fontSize: fontSize20,
                            ),
                          ),
                          TextSpan(
                            text: ' Company',
                            style: TextStyle(
                              fontFamily: fontMedium,
                              color: gBlackColor,
                              fontSize: fontSize20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 2.h),
                    GestureDetector(
                      onTap: () {
                        final target =
                            _scrollController.position.maxScrollExtent * 0.2;
                        _scrollController.animateTo(
                          target,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                        );
                      },
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: secondaryColor.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_downward,
                            color: gWhiteColor,
                            size: 3.h,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 30.h), // Push form below header
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildCard(
                      icon: Icons.science_outlined,
                      title: "Analytical Testing",
                      description:
                          "QuantiLAB started its analytical services as the MTCL back in 1986. Many of our analytical experts from this period are still part of our team, which means that our clients benefit from a wealth of analytical experience and expertise.",
                    ),
                    buildCard(
                      icon: Icons.search,
                      title: "Inspection Services",
                      description:
                          "QuantiLAB started its analytical services as the MTCL back in 1986. Many of our analytical experts from this period are still part of our team, which means that our clients benefit from a wealth of analytical experience and expertise.",
                    ),
                    buildCard(
                      icon: Icons.computer_sharp,
                      title: "Audit & Certification",
                      description:
                          "QuantiLAB started its analytical services as the MTCL back in 1986. Many of our analytical experts from this period are still part of our team, which means that our clients benefit from a wealth of analytical experience and expertise.",
                    ),
                    qualitySystem(),
                    testimonial(),
                    sectionTitle(),
                    FooterWidget(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _showFab
          ? FloatingActionButton(
              onPressed: _scrollToTop,
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_upward,
                  color: gWhiteColor,
                  size: 3.5.h,
                ),
              ),
            )
          : null,
    );
  }

  buildCard({
    IconData? icon,
    String? title,
    String? description,
    func,
  }) {
    return GestureDetector(
      onTap: func,
      child: Container(
        margin: EdgeInsets.only(top: 2.h, left: 6.w, right: 6.w, bottom: 2.h),
        padding: EdgeInsets.only(top: 2.h),
        decoration: BoxDecoration(
          color: gWhiteColor,
          boxShadow: [
            BoxShadow(color: gGreyColor.withOpacity(0.5), blurRadius: 6),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 5.h,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 1.5.h),
              child: Text(
                title ?? '',
                style: TextStyle(
                  fontFamily: kFontMedium,
                  color: gBlackColor,
                  fontSize: fontSize16,
                ),
              ),
            ),
            Text(
              description ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFontBook,
                color: gBlackColor,
                fontSize: fontSize13,
              ),
            ),
            SizedBox(height: 2.h),
            Container(
              height: 0.5.h,
              width: double.maxFinite,
              color: secondaryColor,
            )
          ],
        ),
      ),
    );
  }

  qualitySystem() {
    return Container(
      color: Colors.black,
      padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
      margin: EdgeInsets.symmetric(vertical: 2.h),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Quality System",
            style: TextStyle(
              fontFamily: kFontMedium,
              color: secondaryColor,
              fontSize: fontSize20,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 1.5.h),
            child: Text(
              "QuantiLAB endeavours to maintain a very high level of quality in both its inspection and analytical services.",
              style: TextStyle(
                fontFamily: kFontBook,
                color: gWhiteColor,
                fontSize: fontSize16,
              ),
            ),
          ),
          ButtonWidget(
            text: "Discover More",
            onPressed: () {},
            isLoading: false,
            color: primaryColor,
            radius: 0,
          ),
        ],
      ),
    );
  }

  testimonial() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      child: Column(
        children: [
          Text(
            "Testimonials",
            style: TextStyle(
              fontSize: fontSize20,
              fontFamily: kFontMedium,
              color: secondaryColor,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 1.h),
            child: Text(
              "What our client say about us",
              style: TextStyle(
                fontSize: fontSize18,
                fontFamily: kFontBook,
                color: gBlackColor,
              ),
            ),
          ),
          TestimonialSection(),
        ],
      ),
    );
  }

  sectionTitle() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 1.h),
            child: Text(
              'Accreditation & Memberships',
              style: TextStyle(
                fontSize: fontSize18,
                fontFamily: kFontMedium,
                color: secondaryColor,
              ),
            ),
          ),
          Text(
            "QuantiLAB is accredited ISO/IEC 17025 (full ILAC MRA recognition) by MAURITAS, the official accreditation body of MAURITIUS. Access our accreditation schedule, which outlines the parameters for which we are accredited.",
            style: TextStyle(
              fontSize: fontSize15,
              fontFamily: kFontBook,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 3.h),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: const [
            Text("Agnès Lebreton",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text("Responsable Qualité, Sobroriz",
                style: TextStyle(color: Colors.grey)),
            SizedBox(height: 8),
            Icon(Icons.star, color: Colors.amber),
            SizedBox(height: 8),
            Text(
              "Sobroriz tients à souligner le travail remarquable effectué par le laboratoire QuantiLAB depuis plus de 5 ans maintenant...",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
