import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_network/image_network.dart';

class ViewImageDialog {
  static const double _size = 400;

  static void show(BuildContext context, String filePath) {
    final bool isNetwork = filePath.startsWith('http');
    final bool isBase64 = filePath.startsWith('data:image') || RegExp(r'^[A-Za-z0-9+/=]+$').hasMatch(filePath);

    Widget buildImage() {
      if (kIsWeb) {
        if (isNetwork) {
          // ✅ Regular network image
          return ImageNetwork(
            image: filePath,
            height: _size,
            width: _size,
            fitAndroidIos: BoxFit.contain,
            fitWeb: BoxFitWeb.contain,
            onLoading: const Center(child: CircularProgressIndicator(color: Colors.white)),
            onError: const Center(
              child: Text('Failed to load image', style: TextStyle(color: Colors.white)),
            ),
          );
        } else if (isBase64) {
          // ✅ Base64 image (for web or offline stored)
          return Image.memory(
            base64Decode(_extractBase64(filePath)),
            height: _size,
            width: _size,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Text('Invalid Base64 Image', style: TextStyle(color: Colors.white)),
            ),
          );
        } else {
          // ❌ Blob or invalid URL
          return const Center(
            child: Text('Invalid image source', style: TextStyle(color: Colors.white)),
          );
        }
      } else {
        if (isNetwork) {
          // ✅ Network image on mobile
          return ImageNetwork(
            image: filePath,
            height: _size,
            width: _size,
            fitAndroidIos: BoxFit.contain,
            fitWeb: BoxFitWeb.contain,
            onLoading: const Center(child: CircularProgressIndicator()),
            onError: const Center(child: Text('Failed to load image')),
          );
        } else if (isBase64) {
          // ✅ Base64 image on mobile
          return Image.memory(
            base64Decode(_extractBase64(filePath)),
            height: _size,
            width: _size,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Text('Invalid Base64 Image', style: TextStyle(color: Colors.white)),
            ),
          );
        } else {
          // ✅ Local file path
          return Image.file(
            File(filePath),
            height: _size,
            width: _size,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Text('Failed to load file', style: TextStyle(color: Colors.white)),
            ),
          );
        }
      }
    }

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4,
              child: Center(child: buildImage()),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          ],
        ),
      ),
    );
  }

  // 🔹 Helper to clean "data:image/png;base64,..." prefix if present
  static String _extractBase64(String str) {
    if (str.startsWith('data:image')) {
      final commaIndex = str.indexOf(',');
      return str.substring(commaIndex + 1);
    }
    return str;
  }
}
