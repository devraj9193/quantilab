import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

class TestimonialSection extends StatefulWidget {
  const TestimonialSection({super.key});

  @override
  State<TestimonialSection> createState() => _TestimonialSectionState();
}

class _TestimonialSectionState extends State<TestimonialSection> {
  final List<Testimonial> testimonials = [
    Testimonial(
      name: 'Arasen Moodelly',
      position: 'Quality manager',
      message:
          "QuantiLAB has exceeded our expectations. Their precision and customer service are unmatched!",
      rating: 5.0,
    ),
    Testimonial(
      name: 'Dr H S Mahesha',
      position: 'Quality manager',
      message:
          "Working with QuantiLAB has been a game changer for our quality assurance process.",
      rating: 4.5,
    ),
    Testimonial(
      name: 'Agnes Lebreton',
      position: 'Quality manager',
      message:
          "Reliable, accurate, and efficient. Highly recommend their services.",
      rating: 4.0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30.h,
      // child: CarouselSlider.builder(
      //   itemCount: testimonials.length,
      //   slideTransform: const CubeTransform(),
      //   autoSliderDelay: const Duration(seconds: 8),
      //   enableAutoSlider: true,
      //   unlimitedMode: true,
      //   slideBuilder: (index) {
      //     final item = testimonials[index];
      //     return Padding(
      //       padding: EdgeInsets.symmetric(horizontal: 5 .w,vertical: 1.h),
      //       child: Container(
      //         width: MediaQuery.of(context).size.width * 0.9,
      //         decoration: BoxDecoration(
      //           color: Colors.white,
      //           boxShadow: [
      //             BoxShadow(
      //               color: gGreyColor.withOpacity(0.5),
      //               blurRadius: 5,
      //               offset: Offset(2, 3),
      //             ),
      //           ],
      //         ),
      //         child: Stack(
      //           children: [
      //             Positioned(
      //               top: 0,
      //               right: 0,
      //               child: Container(
      //                 padding: EdgeInsets.only(top: 5,left: 15,right: 5,bottom: 15),
      //                 decoration: BoxDecoration(
      //                   color: secondaryColor,
      //                   borderRadius: BorderRadius.only(
      //                     bottomLeft: Radius.circular(50),
      //                   ),
      //                 ),
      //                 child: Icon(
      //                   Icons.format_quote,
      //                   color: gWhiteColor,
      //                   size: 4.h,
      //                 ),
      //               ),
      //             ),
      //             Padding(
      //               padding: const EdgeInsets.all(16),
      //               child: Column(
      //                 children: [
      //                   Text(
      //                     item.name,
      //                     textAlign: TextAlign.center,
      //                     style: TextStyle(
      //                       fontSize: fontSize18,
      //                       fontFamily: kFontMedium,
      //                       color: gBlackColor,
      //                     ),
      //                   ),
      //                   Text(
      //                     item.position,
      //                     textAlign: TextAlign.center,
      //                     style: TextStyle(
      //                       fontSize: fontSize18,
      //                       fontFamily: kFontBook,
      //                       color: primaryColor,
      //                     ),
      //                   ),
      //                   Padding(
      //                     padding: EdgeInsets.symmetric(vertical: 1.h),
      //                     child: RatingBarIndicator(
      //                       rating: item.rating,
      //                       itemCount: 5,
      //                       itemSize: 20,
      //                       unratedColor: Colors.grey.shade300,
      //                       itemBuilder: (context, _) => Icon(
      //                         Icons.star,
      //                         color: Colors.amber,
      //                       ),
      //                     ),
      //                   ),
      //                   const SizedBox(height: 10),
      //                   Text(
      //                     item.message,
      //                     textAlign: TextAlign.center,
      //                     style: TextStyle(
      //                       fontSize: 16,
      //                       color: Colors.black87,
      //                     ),
      //                   ),
      //                 ],
      //               ),
      //             ),
      //           ],
      //         ),
      //       ),
      //     );
      //   },
      // ),
    );
  }
}

class Testimonial {
  final String message;
  final double rating;
  final String name;
  final String position;

  Testimonial({
    required this.name,
    required this.position,
    required this.message,
    required this.rating,
  });
}

class QuoteClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(size.width, 0); // Top-right corner
    path.lineTo(size.width, size.height); // Down to bottom-right
    path.arcToPoint(
      Offset(0, 0), // Curve to top-left
      radius: Radius.circular(size.width),
      clockwise: false, // Counter-clockwise arc
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
