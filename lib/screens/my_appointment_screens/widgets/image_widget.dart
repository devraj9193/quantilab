import 'package:flutter/material.dart';

class CommonNetworkImage extends StatelessWidget {
  final String? url;
  final double? height;
  final double? width;
  final BoxFit? fit;

  const CommonNetworkImage({
    super.key,
     this.url,
     this.height,
     this.width,
    this.fit = BoxFit.fill,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url ?? '',
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'assets/images/example1.png',
            height: height,
            width: width,
            fit: fit,
          );
        },
      ),
    );
  }
}
